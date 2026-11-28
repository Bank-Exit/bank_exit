// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails";
import "controllers";

// Required by Chartkick Ruby helpers (`line_chart`, `pie_chart`...)
import "chartkick";
import "Chart.bundle";

// @see https://gorails.com/episodes/custom-hotwire-turbo-confirm-modals
Turbo.config.forms.confirm = (message, _element) => {
  let dialog = document.getElementById("turbo-confirm");

  const $body = dialog.querySelector(".body");
  $body.classList.add("text-center");
  $body.innerHTML = message;

  dialog.showModal();

  return new Promise((resolve, _reject) => {
    dialog.addEventListener(
      "close",
      () => {
        resolve(dialog.returnValue == "confirm");
      },
      { once: true },
    );
  });
};

window.addEventListener("click", function (e) {
  document.querySelectorAll(".dropdown").forEach(function (dropdown) {
    if (!dropdown.contains(e.target)) {
      // Click was outside the dropdown, close it
      dropdown.open = false;
    }
  });
});

// After a Turbo navigation, <track> subtitles often disappear because
// the <video> element persists in memory. Cloning it forces the browser
// to re-parse the <track> elements and reload subtitles properly.
document.addEventListener("turbo:render", (_e) => {
  const video = document.querySelector("video[data-reload-subtitles]");
  if (!video) return;

  const clone = video.cloneNode(true);
  video.parentNode.replaceChild(clone, video);
});

// PWA activation
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/service-worker.js");
  });
}
