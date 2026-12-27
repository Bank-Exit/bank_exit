// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails";
import "controllers";

// `allow_browser versions: :modern` in ApplicationController includes browsers
// without Invoker Commands: keep the show-modal buttons working there.
const invokerCommandsSupported =
  "command" in HTMLButtonElement.prototype &&
  "commandForElement" in HTMLButtonElement.prototype;

if (!invokerCommandsSupported) {
  document.addEventListener("click", (event) => {
    const button = event.target.closest?.(
      "button[command='show-modal'][commandfor]",
    );
    if (!button) return;

    event.preventDefault();

    const dialog = document.getElementById(
      button.getAttribute("commandfor"),
    );
    dialog?.showModal?.();
  });
}

// @see https://gorails.com/episodes/custom-hotwire-turbo-confirm-modals
Turbo.config.forms.confirm = (message, _element) => {
  const dialog = document.getElementById("turbo-confirm");

  dialog.querySelector(".body").innerHTML = message;

  dialog.showModal();

  return new Promise((resolve) => {
    dialog.addEventListener(
      "close",
      () => resolve(dialog.returnValue === "confirm"),
      { once: true },
    );
  });
};

// After a Turbo navigation, <track> subtitles often disappear because
// the <video> element persists in memory. Cloning it forces the browser
// to re-parse the <track> elements and reload subtitles properly.
document.addEventListener("turbo:render", () => {
  const video = document.querySelector("video[data-reload-subtitles]");
  if (!video) return;

  video.replaceWith(video.cloneNode(true));
});

// PWA activation
if ("serviceWorker" in navigator) {
  window.addEventListener("load", () => {
    navigator.serviceWorker.register("/service-worker.js");
  });
}
