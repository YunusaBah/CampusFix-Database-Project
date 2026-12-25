$ErrorActionPreference = 'Stop'
$outputPath = Join-Path $PSScriptRoot 'campusfix_complete.sql'
$components = @(
  @{ Path = '01_create_database.sql'; Label = 'DATABASE CREATION' },
  @{ Path = '02_create_tables.sql'; Label = 'TABLES, CONSTRAINTS, INDEXES AND TRIGGERS' },
  @{ Path = '03_insert_sample_data.sql'; Label = 'ONE-TIME SAMPLE DATA' },
  @{ Path = '04_crud_operations.sql'; Label = 'CRUD DEMONSTRATIONS' },
  @{ Path = '05_sql_queries.sql'; Label = 'READ-ONLY QUERY COLLECTION' },
  @{ Path = '06_indexing.sql'; Label = 'INDEX REVIEW AND INDEX CREATION' },
  @{ Path = '07_transactions.sql'; Label = 'COMMIT AND ROLLBACK DEMONSTRATIONS' }
)

$builder = [System.Text.StringBuilder]::new()
[void]$builder.AppendLine('-- GENERATED FILE: rebuild with database/build_complete_sql.ps1.')
[void]$builder.AppendLine('-- ONE-TIME INITIALIZATION ONLY. Requires campusfix_db not to exist.')
[void]$builder.AppendLine('-- Contains the sample INSERTs and CREATE INDEX; never replay on a populated database.')
[void]$builder.AppendLine('-- Component sources are concatenated once each, in dependency order.')
[void]$builder.AppendLine()

foreach ($component in $components) {
  $path = Join-Path $PSScriptRoot $component.Path
  if (-not (Test-Path -LiteralPath $path)) {
    throw "Required SQL component not found: $path"
  }
  [void]$builder.AppendLine("-- =====================================================================")
  [void]$builder.AppendLine("-- BEGIN $($component.Label): $($component.Path)")
  [void]$builder.AppendLine("-- =====================================================================")
  $content = [IO.File]::ReadAllText($path)
  $keepCommentPattern = 'one-time|never replay|intentionally does not use IF NOT EXISTS|inspect campusfix_db|confirming campusfix_db|Foreign keys use RESTRICT|Execute once|Do not rerun|Safe to run|rolled back|Do not INSERT|intended to be applied once|verify this index exists|Do not add another copy|COMMIT completes|ROLLBACK demonstrates|ACID:|same InnoDB|failure rolls back'
  $content = [regex]::Replace(
    $content,
    '(?m)^\s*--(?!.*(?:' + $keepCommentPattern + ')).*(?:\r?\n|$)',
    ''
  )
  [void]$builder.AppendLine($content)
  [void]$builder.AppendLine()
}

[IO.File]::WriteAllText($outputPath, $builder.ToString(), [Text.UTF8Encoding]::new($false))
Write-Output "Generated consolidated SQL from $($components.Count) components: $outputPath"
