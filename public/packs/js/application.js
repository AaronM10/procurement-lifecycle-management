(self["webpackChunkapp"] = self["webpackChunkapp"] || []).push([["application"],{

/***/ "./app/packs/entrypoints/application.js":
/*!**********************************************!*\
  !*** ./app/packs/entrypoints/application.js ***!
  \**********************************************/
/***/ (function(__unused_webpack_module, __webpack_exports__, __webpack_require__) {

"use strict";
__webpack_require__.r(__webpack_exports__);
/* harmony import */ var _rails_ujs__WEBPACK_IMPORTED_MODULE_0__ = __webpack_require__(/*! @rails/ujs */ "./node_modules/@rails/ujs/lib/assets/compiled/rails-ujs.js");
/* harmony import */ var _rails_ujs__WEBPACK_IMPORTED_MODULE_0___default = /*#__PURE__*/__webpack_require__.n(_rails_ujs__WEBPACK_IMPORTED_MODULE_0__);
/* harmony import */ var bootstrap__WEBPACK_IMPORTED_MODULE_1__ = __webpack_require__(/*! bootstrap */ "./node_modules/bootstrap/dist/js/bootstrap.esm.js");
/* harmony import */ var _scripts_sidebar__WEBPACK_IMPORTED_MODULE_2__ = __webpack_require__(/*! ../scripts/sidebar */ "./app/packs/scripts/sidebar.js");
/* harmony import */ var _scripts_sidebar__WEBPACK_IMPORTED_MODULE_2___default = /*#__PURE__*/__webpack_require__.n(_scripts_sidebar__WEBPACK_IMPORTED_MODULE_2__);



_rails_ujs__WEBPACK_IMPORTED_MODULE_0___default().start();

/***/ }),

/***/ "./app/packs/scripts/sidebar.js":
/*!**************************************!*\
  !*** ./app/packs/scripts/sidebar.js ***!
  \**************************************/
/***/ (function() {

const storageKey = "dashboardSidebarCollapsed";
document.addEventListener("DOMContentLoaded", initSidebar);
document.addEventListener("turbo:load", initSidebar);
document.addEventListener("pageshow", initSidebar);
document.addEventListener("click", function (event) {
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

/***/ })

},
/******/ function(__webpack_require__) { // webpackRuntimeModules
/******/ var __webpack_exec__ = function(moduleId) { return __webpack_require__(__webpack_require__.s = moduleId); }
/******/ __webpack_require__.O(0, ["vendors-node_modules_bootstrap_dist_js_bootstrap_esm_js","vendors-node_modules_rails_ujs_lib_assets_compiled_rails-ujs_js"], function() { return __webpack_exec__("./app/packs/entrypoints/application.js"); });
/******/ var __webpack_exports__ = __webpack_require__.O();
/******/ }
]);
//# sourceMappingURL=application.js.map