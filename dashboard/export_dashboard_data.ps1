param(
  [string]$OutputPath = (Join-Path $PSScriptRoot 'data/dashboard_data.json')
)

$ErrorActionPreference = 'Stop'
$mysqlPath = 'C:\Program Files\MySQL\MySQL Server 9.6\bin\mysql.exe'
if (-not (Test-Path -LiteralPath $mysqlPath)) {
  throw "MySQL client not found at $mysqlPath"
}

function Invoke-CampusFixQuery([string]$Query) {
  $arguments = @(
    '--login-path=campusfix', '--protocol=TCP', '--host=127.0.0.1',
    '--port=3306', '--database=campusfix_db', '--batch', '--raw',
    '--skip-column-names', '--execute', $Query
  )
  $output = & $mysqlPath @arguments
  if ($LASTEXITCODE -ne 0) {
    throw "MySQL export query failed with exit code $LASTEXITCODE"
  }
  return @($output)
}

$metricsQuery = @'
SELECT COUNT(*),
       COALESCE(SUM(status = 'resolved'), 0),
       COALESCE(SUM(status IN ('submitted', 'acknowledged', 'on_hold')), 0),
       COALESCE(SUM(status = 'in_progress'), 0),
       (SELECT COUNT(*) FROM users),
       (SELECT COUNT(*) FROM assignments),
       (SELECT ROUND(AVG(rating), 2) FROM feedback),
       DATE_FORMAT(CURRENT_TIMESTAMP(), '%Y-%m-%dT%H:%i:%s')
FROM issues;
'@
$metricsLine = (Invoke-CampusFixQuery $metricsQuery | Select-Object -First 1)
$metricsParts = $metricsLine -split "`t", 8
if ($metricsParts.Count -ne 8) { throw 'Unexpected metrics result shape from MySQL.' }

$statusQuery = @'
SELECT JSON_ARRAY(s.status, COUNT(i.issue_id))
FROM (
  SELECT 'submitted' AS status UNION ALL SELECT 'acknowledged'
  UNION ALL SELECT 'in_progress' UNION ALL SELECT 'on_hold'
  UNION ALL SELECT 'resolved' UNION ALL SELECT 'closed' UNION ALL SELECT 'rejected'
) AS s
LEFT JOIN issues AS i ON i.status = s.status
GROUP BY s.status
ORDER BY FIELD(s.status, 'submitted', 'acknowledged', 'in_progress', 'on_hold', 'resolved', 'closed', 'rejected');
'@
$statusRows = foreach ($line in (Invoke-CampusFixQuery $statusQuery)) {
  $pair = ConvertFrom-Json -InputObject $line
  [ordered]@{ status = [string]$pair[0]; count = [int]$pair[1] }
}

$roleQuery = @'
SELECT JSON_ARRAY(role, COUNT(*))
FROM users
GROUP BY role
ORDER BY FIELD(role, 'student', 'admin', 'maintenance_staff');
'@
$roleCounts = [ordered]@{ student = 0; admin = 0; maintenance_staff = 0 }
foreach ($line in (Invoke-CampusFixQuery $roleQuery)) {
  $pair = ConvertFrom-Json -InputObject $line
  $roleCounts[[string]$pair[0]] = [int]$pair[1]
}

$categoryQuery = @'
SELECT JSON_ARRAY(c.category_name, COUNT(i.issue_id))
FROM categories AS c
LEFT JOIN issues AS i ON i.category_id = c.category_id
GROUP BY c.category_id, c.category_name
ORDER BY c.category_name;
'@
$categoryRows = foreach ($line in (Invoke-CampusFixQuery $categoryQuery)) {
  $pair = ConvertFrom-Json -InputObject $line
  [ordered]@{ category = [string]$pair[0]; count = [int]$pair[1] }
}

$recentQuery = @'
SELECT JSON_ARRAY(
  i.issue_id, i.title, CONCAT(u.first_name, ' ', u.last_name), c.category_name,
  CONCAT(l.campus_name, ' / ', l.building_name, ' / ', l.location_name),
  i.priority, i.status, DATE_FORMAT(i.reported_at, '%Y-%m-%d %H:%i:%s')
)
FROM issues AS i
JOIN users AS u ON u.user_id = i.reporter_user_id
JOIN categories AS c ON c.category_id = i.category_id
JOIN locations AS l ON l.location_id = i.location_id
ORDER BY i.reported_at DESC, i.issue_id DESC
LIMIT 10;
'@
$recentRows = foreach ($line in (Invoke-CampusFixQuery $recentQuery)) {
  $row = ConvertFrom-Json -InputObject $line
  [ordered]@{
    issueId = [int]$row[0]
    title = [string]$row[1]
    reporter = [string]$row[2]
    category = [string]$row[3]
    location = [string]$row[4]
    priority = [string]$row[5]
    status = [string]$row[6]
    reportedAt = [string]$row[7]
  }
}

$payload = [ordered]@{
  generatedAt = ([datetime]::ParseExact($metricsParts[7], 'yyyy-MM-ddTHH:mm:ss', [Globalization.CultureInfo]::InvariantCulture)).ToString('o')
  source = [ordered]@{
    database = 'campusfix_db'
    method = 'dashboard/export_dashboard_data.ps1 using the campusfix MySQL login path'
    includesCredentials = $false
  }
  metrics = [ordered]@{
    totalIssues = [int]$metricsParts[0]
    resolvedIssues = [int]$metricsParts[1]
    pendingIssues = [int]$metricsParts[2]
    inProgressIssues = [int]$metricsParts[3]
    registeredUsers = [int]$metricsParts[4]
    totalAssignments = [int]$metricsParts[5]
    averageFeedbackRating = if ($metricsParts[6] -eq 'NULL') { $null } else { [decimal]$metricsParts[6] }
  }
  usersByRole = $roleCounts
  issuesByStatus = @($statusRows)
  issuesByCategory = @($categoryRows)
  recentIssues = @($recentRows)
}

$json = $payload | ConvertTo-Json -Depth 8
$outputDirectory = Split-Path -Parent $OutputPath
New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null
$resolvedOutputPath = [IO.Path]::GetFullPath($OutputPath)
[IO.File]::WriteAllText($resolvedOutputPath, $json + [Environment]::NewLine, [Text.UTF8Encoding]::new($false))
Write-Output "Dashboard snapshot written from campusfix_db: $resolvedOutputPath"
