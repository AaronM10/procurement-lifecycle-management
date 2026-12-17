function initAutoDismissNotices() {
  document.querySelectorAll("[data-auto-dismiss='true']").forEach(function(notice) {
    if (notice.dataset.autoDismissStarted === "true") {
      return;
    }

    notice.dataset.autoDismissStarted = "true";

    window.setTimeout(function() {
      notice.classList.add("is-dismissing");

      window.setTimeout(function() {
        notice.remove();
      }, 250);
    }, 10000);
  });
}

document.addEventListener("DOMContentLoaded", initAutoDismissNotices);
document.addEventListener("turbo:load", initAutoDismissNotices);
