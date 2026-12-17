import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "controllers/helpers/debounce";
import { get } from "@rails/request.js";

export default class extends Controller {
  static targets = ["input", "spinner", "frame", "status", "summary"];
  static debounces = ["search"];
  static values = {
    searchUrl: String,
  };

  #lastQuery;
  #request;

  connect() {
    useDebounce(this, { wait: 300 });

    this.inputTarget.focus();
  }

  disconnect() {
    this.#request?.abort();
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

    // E.g. a space typed then removed.
    if (query === this.#lastQuery) return;

    this.#lastQuery = query;

    // A slower previous response would replace the results of this query.
    this.#request?.abort();
    this.#request = null;

    if (query.length < 3) {
      if (this.hasFrameTarget) {
        this.frameTarget.innerHTML = this.initialContent;
      }

      this.statusTarget.textContent = "";

      this.spinnerTarget.classList.add("hidden");
      return;
    }

    const request = new AbortController();
    this.#request = request;

    this.spinnerTarget.classList.remove("hidden");

    try {
      await get(this.searchUrlValue, {
        query: { query },
        responseKind: "turbo-stream",
        signal: request.signal,
      });
    } catch (error) {
      if (error.name === "AbortError") return;

      // The same query can be sent again once failed.
      this.#lastQuery = null;
      throw error;
    } finally {
      // The spinner belongs to the request which replaced this one.
      if (this.#request === request) {
        this.spinnerTarget.classList.add("hidden");
      }
    }
  }
}
