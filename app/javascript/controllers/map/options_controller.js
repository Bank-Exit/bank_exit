import { Controller } from "@hotwired/stimulus";
import { afterStreamRender } from "controllers/helpers/stream_render";

export default class extends Controller {
  static targets = ["fitBounds", "gestureHandling"];

  connect() {
    this.#syncCheckboxes();
    // The filters morph the options unchecked, as rendered by the server.
    this.removeStreamListener = afterStreamRender(() =>
      this.#syncCheckboxes(),
    );
  }

  disconnect() {
    this.removeStreamListener();
  }

  toggleFitBounds(e) {
    if (e.target.checked) {
      localStorage.setItem("force-fit-bounds", true);
    } else {
      localStorage.removeItem("force-fit-bounds");
    }

    this.dispatch("toggleFitBounds", {
      detail: { checked: e.target.checked },
    });
  }

  toggleGestureHandling(e) {
    if (e.target.checked) {
      localStorage.setItem("force-gesture-handling", true);
    } else {
      localStorage.removeItem("force-gesture-handling");
    }

    this.dispatch("toggleGestureHandling");
  }

  // Also unchecks them: the browser can restore a checked box, e.g. on
  // reload, while the option is disabled.
  #syncCheckboxes() {
    this.fitBoundsTarget.checked =
      localStorage.getItem("force-fit-bounds") === "true";
    this.gestureHandlingTarget.checked =
      localStorage.getItem("force-gesture-handling") === "true";
  }
}
