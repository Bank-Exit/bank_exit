import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "controllers/helpers/debounce";
import { get } from "@rails/request.js";

export default class extends Controller {
  static targets = ["input", "spinner", "frame", "status", "summary"];
  static debounces = ["search"];
  static values = {
    searchUrl: String,
  };

  connect() {
    useDebounce(this, { wait: 300 });

    this.inputTarget.focus();
  }

  toggle() {
    if (!this.element.open) return;

    if (!this.frameTarget.src) {
      this.frameTarget.src = this.searchUrlValue;
    }
  }

  // Read the results count to screen readers once the results are rendered.
  summaryTargetConnected(summary) {
    this.statusTarget.textContent = summary.textContent.trim();
  }

  loaded() {
    if (this.initialContent) return;

    this.initialContent = this.frameTarget.innerHTML;
  }

  // The clear button hides once the field is empty: the focus goes back
  // to the field instead of being lost.
  clear() {
    this.inputTarget.focus();
    this.search();
  }

  async search() {
    const query = this.inputTarget.value.trim();

    if (query.length < 3) {
      if (this.hasFrameTarget) {
        this.frameTarget.innerHTML = this.initialContent;
      }

      this.statusTarget.textContent = "";

      this.spinnerTarget.classList.add("hidden");
      return;
    }

    this.spinnerTarget.classList.remove("hidden");

    try {
      await get(this.searchUrlValue, {
        query: { query },
        responseKind: "turbo-stream",
      });
    } finally {
      this.spinnerTarget.classList.add("hidden");
    }
  }
}
