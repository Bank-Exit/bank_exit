import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "controllers/helpers/debounce";
import { get } from "@rails/request.js";

export default class extends Controller {
  static targets = [
    "input",
    "highlight",
    "spinner",
    "frame",
    "status",
    "summary",
  ];
  static debounces = ["search"];
  static values = {
    searchUrl: String,
    filterKeys: Array,
  };

  #filterWord;
  #filterStart;
  #lastQuery;
  #request;

  connect() {
    useDebounce(this, { wait: 300 });

    const keys = this.filterKeysValue.join("|");

    // Same words as `MerchantSearchQuery::FILTER_WORD`.
    this.#filterWord = new RegExp(`^(${keys}):\\S+$`, "i");
    this.#filterStart = new RegExp(`^(${keys}):`, "i");

    // Without JavaScript, the field shows its own text.
    this.element.toggleAttribute("data-highlighting", true);

    this.inputTarget.focus();
    this.highlight();
  }

  disconnect() {
    this.#request?.abort();
    this.element.removeAttribute("data-highlighting");
    this.element.removeAttribute("data-filtering");
  }

  // Copies the field text in its backdrop, the filter words in badges.
  // `data-filtering` widens the spaces between them, see the field.
  highlight() {
    const words = this.inputTarget.value.split(/(\s+)/);
    const nodes = words.map((word) => this.#highlightedWord(word));
    const filtering = nodes.some((node) => node instanceof Element);

    this.element.toggleAttribute("data-filtering", filtering);
    this.highlightTarget.replaceChildren(...nodes);
    this.syncScroll();
  }

  // A text longer than the field scrolls it: the backdrop follows.
  syncScroll() {
    this.highlightTarget.scrollLeft = this.inputTarget.scrollLeft;
  }

  // Read when the debounced search runs, not when it is called: a filter
  // typed in the meantime is not searched either.
  #isTypingFilter() {
    const { value, selectionStart, selectionEnd } = this.inputTarget;
    if (selectionStart !== selectionEnd) return false;

    const wordBeforeCaret = value.slice(0, selectionStart).match(/\S*$/)[0];

    return this.#filterStart.test(wordBeforeCaret);
  }

  #highlightedWord(word) {
    if (!this.#filterWord.test(word)) return document.createTextNode(word);

    // The value can also hold a colon.
    const valueStart = word.indexOf(":") + 1;
    const filterKey = word.slice(0, valueStart);
    const value = word.slice(valueStart);

    const key = document.createElement("span");
    key.className = "search-filter-key";
    key.textContent = filterKey;

    // See `components/search-filters.css`.
    const badge = document.createElement("span");
    const keyName = filterKey.slice(0, -1).toLowerCase();
    badge.className = `search-filter search-filter-${keyName}`;
    badge.append(key, value);

    return badge;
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
    if (this.initialContent !== undefined) return;

    this.initialContent = this.frameTarget.innerHTML;
  }

  // The Enter key opens the map with the filters of the field. Without
  // filter, the results are already listed below.
  submit(event) {
    if (!this.element.hasAttribute("data-filtering")) event.preventDefault();
  }

  // The clear button hides once the field is empty: the focus goes back
  // to the field instead of being lost.
  clear() {
    // The `reset` event comes before the field is emptied.
    this.highlightTarget.replaceChildren();
    this.element.removeAttribute("data-filtering");
    this.inputTarget.focus();
    this.search();
  }

  // Debounced: only the last call runs, with its event. A filter is searched
  // once its value is typed in full (`search-filters:complete` event), chosen
  // in the suggestions or followed by a space, which moves the caret out of
  // it.
  async search(event) {
    const completeFilter = event?.type === "search-filters:complete";
    if (!completeFilter && this.#isTypingFilter()) return;

    const query = this.inputTarget.value.trim();

    // E.g. a space typed then removed.
    if (query === this.#lastQuery) return;

    this.#lastQuery = query;

    // A slower previous response would replace the results of this query.
    this.#request?.abort();
    this.#request = null;

    if (query.length < 3) {
      if (this.hasFrameTarget && this.initialContent !== undefined) {
        this.frameTarget.innerHTML = this.initialContent;
      }

      this.statusTarget.textContent = "";

      this.#showLoading(false);
      return;
    }

    const request = new AbortController();
    this.#request = request;

    this.#showLoading(true);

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
      if (this.#request === request) this.#showLoading(false);
    }
  }

  // The results are also marked busy for the screen readers, which do not
  // see the spinner.
  #showLoading(loading) {
    this.spinnerTarget.classList.toggle("hidden", !loading);

    if (!this.hasFrameTarget) return;

    // An empty `aria-busy` would mean false.
    if (loading) {
      this.frameTarget.setAttribute("aria-busy", "true");
    } else {
      this.frameTarget.removeAttribute("aria-busy");
    }
  }
}
