import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "controllers/helpers/debounce";
import { get } from "@rails/request.js";

export default class extends Controller {
  static debounces = ["search"];
  static targets = ["input", "datalist"];
  static values = {
    searchUrl: String,
    minChars: { type: Number, default: 3 },
  };

  #request;

  connect() {
    useDebounce(this, { wait: 250 });
  }

  disconnect() {
    this.#request?.abort();
  }

  search() {
    const query = this.inputTarget.value.trim();

    if (query.length < this.minCharsValue) {
      this.#request?.abort();
      this.#request = null;
      this.clearSuggestions();
      return;
    }

    this.fetchResults(query);
  }

  async fetchResults(query) {
    this.#request?.abort();

    const request = new AbortController();
    this.#request = request;

    try {
      const response = await get(this.searchUrlValue, {
        responseKind: "json",
        query: { q: query },
        signal: request.signal,
      });

      if (!response.ok) return;

      const results = await response.json;

      // A slower previous response would replace the latest suggestions.
      if (this.#request !== request) return;

      this.renderSuggestions(results);
    } catch (error) {
      if (error.name === "AbortError") return;

      throw error;
    } finally {
      if (this.#request === request) this.#request = null;
    }
  }

  renderSuggestions(results) {
    this.clearSuggestions();

    results.forEach(({ value }) => {
      const option = document.createElement("option");
      option.value = value;

      this.datalistTarget.append(option);
    });
  }

  clearSuggestions() {
    this.datalistTarget.replaceChildren();
  }
}
