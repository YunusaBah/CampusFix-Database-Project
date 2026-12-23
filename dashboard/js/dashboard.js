const formatNumber = new Intl.NumberFormat();
const statusNames = {
  submitted: "Submitted",
  acknowledged: "Acknowledged",
  in_progress: "In progress",
  on_hold: "On hold",
  resolved: "Resolved",
  closed: "Closed",
  rejected: "Rejected",
};

const statusColors = {
  submitted: "#d59a3d",
  acknowledged: "#8a78b1",
  in_progress: "#4b83a5",
  on_hold: "#bd8550",
  resolved: "#4e8c63",
  closed: "#91a099",
  rejected: "#bc6559",
};

function setMetric(id, value) {
  const target = document.getElementById(id);
  target.textContent = value == null ? "—" : formatNumber.format(value);
}

function dateLabel(value) {
  if (!value) return "—";
  const date = new Date(value.replace(" ", "T") + (value.endsWith("Z") ? "" : "Z"));
  return new Intl.DateTimeFormat(undefined, { month: "short", day: "numeric" }).format(date);
}

function displayStatus(status) {
  return statusNames[status] || status;
}

function safeClass(value) {
  return String(value).toLowerCase().replaceAll("_", "-").replace(/[^a-z0-9-]/g, "");
}

function renderTable(rows) {
  const body = document.getElementById("recent-issues-body");
  const query = document.getElementById("issue-search").value.trim().toLowerCase();
  const status = document.getElementById("status-filter").value;
  const filtered = rows.filter((row) => {
    const text = [row.title, row.reporter, row.category, row.location].join(" ").toLowerCase();
    return (!query || text.includes(query)) && (status === "all" || row.status === status);
  });

  if (!filtered.length) {
    body.innerHTML = '<tr><td colspan="7" class="empty-row">No reports match these filters.</td></tr>';
    document.getElementById("table-count").textContent = "0 reports";
    return;
  }

  body.innerHTML = filtered.map((row) => `
    <tr>
      <td class="issue-cell" title="${escapeHtml(row.title)}">${escapeHtml(row.title)}</td>
      <td>${escapeHtml(row.reporter)}</td>
      <td>${escapeHtml(row.category)}</td>
      <td>${escapeHtml(row.location)}</td>
      <td><span class="priority priority-${safeClass(row.priority)}">${escapeHtml(capitalize(row.priority))}</span></td>
      <td><span class="status-pill status-${safeClass(row.status)}">${escapeHtml(displayStatus(row.status))}</span></td>
      <td>${escapeHtml(dateLabel(row.reportedAt))}</td>
    </tr>`).join("");
  document.getElementById("table-count").textContent = `${filtered.length} ${filtered.length === 1 ? "report" : "reports"}`;
}

function escapeHtml(value) {
  return String(value ?? "").replace(/[&<>"']/g, (character) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
  })[character]);
}

function capitalize(value) {
  return String(value ?? "").replace(/^./, (first) => first.toUpperCase());
}

function renderStatusChart(rows) {
  const canvas = document.getElementById("status-chart");
  if (!window.Chart) {
    canvas.parentElement.textContent = "Chart.js could not load. Check the network connection and refresh.";
    return;
  }
  new Chart(canvas, {
    type: "doughnut",
    data: {
      labels: rows.map((row) => displayStatus(row.status)),
      datasets: [{
        data: rows.map((row) => row.count),
        backgroundColor: rows.map((row) => statusColors[row.status] || "#a7b3aa"),
        borderWidth: 2,
        borderColor: "#fff",
        hoverOffset: 5,
      }],
    },
    options: {
      maintainAspectRatio: false,
      cutout: "70%",
      plugins: {
        legend: { position: "bottom", labels: { usePointStyle: true, pointStyle: "circle", boxWidth: 7, boxHeight: 7, padding: 14, color: "#68766e", font: { family: "DM Sans", size: 9 } } },
        tooltip: { callbacks: { label: (context) => ` ${context.label}: ${formatNumber.format(context.parsed)}` } },
      },
    },
  });
}

function renderCategoryChart(rows) {
  const canvas = document.getElementById("category-chart");
  if (!window.Chart) return;
  const shortNames = {
    "Building Infrastructure": "Building",
    "Classroom Furniture": "Furniture",
    "Computer Equipment": "Computers",
    "Electrical Fault": "Electrical",
    "Internet Connectivity": "Internet",
    "Library Equipment": "Library",
    "Projection Equipment": "Projection",
  };
  new Chart(canvas, {
    type: "bar",
    data: {
      labels: rows.map((row) => shortNames[row.category] || row.category),
      datasets: [{
        data: rows.map((row) => row.count),
        backgroundColor: rows.map((_, index) => index % 2 ? "#88a995" : "#3d785f"),
        borderRadius: 4,
        barThickness: 11,
      }],
    },
    options: {
      indexAxis: "y",
      maintainAspectRatio: false,
      scales: {
        x: { beginAtZero: true, ticks: { precision: 0, color: "#89948d", font: { family: "DM Sans", size: 8 } }, grid: { color: "#edf0ed" }, border: { display: false } },
        y: { ticks: { color: "#65736a", font: { family: "DM Sans", size: 8 } }, grid: { display: false }, border: { display: false } },
      },
      plugins: { legend: { display: false }, tooltip: { callbacks: {
        title: (items) => rows[items[0].dataIndex]?.category || "Category",
        label: (context) => ` ${formatNumber.format(context.parsed.x)} reports`,
      } } },
    },
  });
}

function populateStatusFilter(statusRows) {
  const filter = document.getElementById("status-filter");
  for (const row of statusRows) {
    const option = document.createElement("option");
    option.value = row.status;
    option.textContent = displayStatus(row.status);
    filter.append(option);
  }
}

async function loadDashboard() {
  try {
    const response = await fetch("data/dashboard_data.json", { cache: "no-store" });
    if (!response.ok) throw new Error(`Snapshot request returned ${response.status}`);
    const data = await response.json();

    setMetric("metric-total", data.metrics.totalIssues);
    setMetric("metric-resolved", data.metrics.resolvedIssues);
    setMetric("metric-pending", data.metrics.pendingIssues);
    setMetric("metric-progress", data.metrics.inProgressIssues);
    setMetric("metric-users", data.metrics.registeredUsers);
    const roleCounts = data.usersByRole || {};
    document.getElementById("metric-users-foot").textContent = `${formatNumber.format(roleCounts.student || 0)} students · ${formatNumber.format(roleCounts.admin || 0)} admins · ${formatNumber.format(roleCounts.maintenance_staff || 0)} maintenance staff`;
    setMetric("metric-assignments", data.metrics.totalAssignments);
    document.getElementById("metric-rating").textContent = data.metrics.averageFeedbackRating == null
      ? "—" : Number(data.metrics.averageFeedbackRating).toFixed(2);
    document.getElementById("snapshot-time").textContent = new Intl.DateTimeFormat(undefined, {
      dateStyle: "medium", timeStyle: "short",
    }).format(new Date(data.generatedAt));

    populateStatusFilter(data.issuesByStatus);
    document.getElementById("issue-search").addEventListener("input", () => renderTable(data.recentIssues));
    document.getElementById("status-filter").addEventListener("change", () => renderTable(data.recentIssues));
    renderTable(data.recentIssues);
    renderStatusChart(data.issuesByStatus);
    renderCategoryChart(data.issuesByCategory);
  } catch (error) {
    console.error("CampusFix dashboard snapshot failed to load:", error);
    document.getElementById("load-error").hidden = false;
    document.getElementById("recent-issues-body").innerHTML = '<tr><td colspan="7" class="empty-row">Snapshot unavailable.</td></tr>';
  }
}

loadDashboard();
