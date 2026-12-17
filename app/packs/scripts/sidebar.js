const storageKey = "dashboardSidebarCollapsed";

document.addEventListener("DOMContentLoaded", initSidebar);
document.addEventListener("turbo:load", initSidebar);
document.addEventListener("pageshow", initSidebar);

document.addEventListener("click", function(event) {
  const toggler = event.target.closest("#sidebar-toggler");
  if (!toggler) return;

  const sidebar = document.querySelector(".dashboard-sidebar");
  if (!sidebar) return;

  const collapsed = !sidebar.classList.contains("is-collapsed");
  setSidebarState(collapsed);
  storeState(collapsed);
});

function initSidebar() {
  const toggler = document.getElementById("sidebar-toggler");
  const sidebar = document.querySelector(".dashboard-sidebar");

  if (toggler && sidebar) {
    setSidebarState(getStoredState());
  }
}

function setSidebarState(collapsed) {
  const toggler = document.getElementById("sidebar-toggler");
  const sidebar = document.querySelector(".dashboard-sidebar");
  const topbar = document.querySelector(".dashboard-topbar");
  const main = document.querySelector(".dashboard-main");

  if (!toggler || !sidebar) return;

  sidebar.classList.toggle("is-collapsed", collapsed);
  document.documentElement.classList.toggle("dashboard-sidebar-collapsed", collapsed);
  if (topbar) topbar.classList.toggle("is-expanded", collapsed);
  if (main) main.classList.toggle("is-expanded", collapsed);
  toggler.setAttribute("aria-expanded", String(!collapsed));
  toggler.setAttribute("aria-label", collapsed ? "Expand sidebar" : "Collapse sidebar");
}

function getStoredState() {
  try {
    return window.localStorage.getItem(storageKey) === "true";
  } catch (error) {
    return false;
  }
}

function storeState(collapsed) {
  try {
    window.localStorage.setItem(storageKey, String(collapsed));
  } catch (error) {
    // Ignore storage errors; the toggle should still work for this page.
  }
}
