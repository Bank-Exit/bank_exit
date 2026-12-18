import { Controller } from "@hotwired/stimulus";
import { get } from "@rails/request.js";

const MAX_SUGGESTIONS = 8;

// Suggests the values of the filter typed at the caret of the search field,
// e.g. the countries after `country:fr`, and inserts the chosen one.
export default class extends Controller {
  static targets = ["input", "listbox"];
  static values = {
    url: String,
    coinLogos: Object,
  };

  #suggestions;
  #filter;
  #options = [];
  #activeIndex = -1;
  #inserting = false;
  #measure;
  #colorClass;

  disconnect() {
    this.close();
  }

  async suggest() {
    // The inserted value would suggest itself again.
    if (this.#inserting) return;
    if (!this.#filterAtCaret()) return this.close();

    const suggestions = await this.#loadedSuggestions();

    // The field can have changed while the suggestions were loading.
    const filter = this.#filterAtCaret();
    const filterSuggestions = filter && suggestions[filter.key];
    if (!filterSuggestions) return this.close();

    this.#render(this.#matching(filterSuggestions, filter), filter);

    // A value typed in full is searched without being chosen, see the
    // `research` controller.
    if (this.#isComplete(filterSuggestions, filter)) this.dispatch("complete");
  }

  navigate(event) {
    if (this.listboxTarget.hidden) return;

    const count = this.#options.length;

    switch (event.key) {
      case "ArrowDown":
        this.#activate((this.#activeIndex + 1) % count);
        break;
      case "ArrowUp":
        this.#activate((this.#activeIndex - 1 + count) % count);
        break;
      case "Enter":
        this.#insert(this.#activeIndex);
        break;
      // Moves the focus, as announced in the footer of the search.
      case "Tab":
        this.close();
        return;
      case "Escape":
        // Closes the suggestions, not the modal.
        this.close();
        break;
      default:
        return;
    }

    event.preventDefault();
  }

  // Listened on `mousedown`: a click would first blur the field, which
  // closes the suggestions.
  pick(event) {
    event.preventDefault();

    this.#insert(event.params.index);
  }

  // Adds a filter key from the hint of the search, to choose its value in
  // the suggestions. A key already typed gets the caret at its end instead.
  addFilter({ params: { key } }) {
    const field = this.inputTarget;
    const typedFilter = field.value.match(new RegExp(`(?:^|\\s)${key}:\\S*`, "i"));

    if (!typedFilter) {
      const separator = field.value === "" || /\s$/.test(field.value) ? "" : " ";
      field.value += `${separator}${key}:`;
    }

    const caret = typedFilter
      ? typedFilter.index + typedFilter[0].length
      : field.value.length;

    field.focus();
    field.setSelectionRange(caret, caret);

    // Highlights the field and suggests the values, as when typing.
    field.dispatchEvent(new Event("input", { bubbles: true }));
  }

  close() {
    this.#filter = null;
    this.#options = [];
    this.#activeIndex = -1;

    this.listboxTarget.hidden = true;
    this.listboxTarget.replaceChildren();
    this.inputTarget.setAttribute("aria-expanded", "false");
    this.inputTarget.removeAttribute("aria-activedescendant");
  }

  // Filter word around the caret, e.g. `country:fr,be` with the caret
  // after `b`: its key, the value being typed and its position.
  #filterAtCaret() {
    const { value, selectionStart, selectionEnd } = this.inputTarget;
    if (selectionStart !== selectionEnd) return null;

    const before = value.slice(0, selectionStart);
    const word = before.match(/\S*$/)[0];
    const filterMatch = word.match(/^([a-z]+):(.*)$/i);
    if (!filterMatch) return null;

    const [, key, values] = filterMatch;
    const typedValues = values.split(",");
    const query = typedValues.pop();
    const after = value.slice(selectionStart).match(/^[^\s,]*/)[0];

    return {
      key: key.toLowerCase(),
      query,
      chosenValues: typedValues,
      start: selectionStart - query.length,
      end: selectionStart + after.length,
    };
  }

  #loadedSuggestions() {
    this.#suggestions ??= get(this.urlValue, { responseKind: "json" })
      .then((response) => {
        if (!response.ok) throw new Error(`Status ${response.statusCode}`);

        return response.json;
      })
      .catch((error) => {
        // Loaded again on the next suggestion.
        this.#suggestions = null;
        throw error;
      });

    return this.#suggestions;
  }

  // Suggestions with a word of their value, label or aliases starting with
  // the query, without the values already typed.
  #matching(suggestions, { query, chosenValues }) {
    const typed = `-${normalize(query)}`;
    const chosen = chosenValues.map(normalize);

    const matching = suggestions.filter((suggestion) => {
      if (chosen.includes(normalize(suggestion.value))) return false;

      return names(suggestion).some((name) => `-${name}`.includes(typed));
    });

    return matching.slice(0, MAX_SUGGESTIONS);
  }

  // The query is exactly the value, the label or an alias of a suggestion,
  // e.g. `FR`, `france` or `xmr`.
  #isComplete(suggestions, { query }) {
    const typed = normalize(query);
    if (!typed) return false;

    return suggestions.some((suggestion) => names(suggestion).includes(typed));
  }

  #render(suggestions, filter) {
    if (suggestions.length === 0) return this.close();

    this.#filter = filter;
    this.#colorAs(filter);
    this.#options = suggestions.map((suggestion, index) =>
      this.#option(suggestion, index),
    );

    this.listboxTarget.replaceChildren(...this.#options);
    this.listboxTarget.hidden = false;
    this.#alignWith(filter);
    this.inputTarget.setAttribute("aria-expanded", "true");
    this.#activate(0);
  }

  // Colors the suggestions like the filter in the field, by setting its
  // `--search-filter-color`.
  #colorAs({ key }) {
    const { classList } = this.listboxTarget;

    classList.remove(this.#colorClass);
    this.#colorClass = `search-filter-${key}`;
    classList.add(this.#colorClass);
  }

  // Moves the suggestions under the value being typed, measured with the
  // font of the field, without overflowing it on the right.
  #alignWith({ start }) {
    const field = this.inputTarget;
    const style = getComputedStyle(field);

    // The `font` shorthand is empty in the computed style of Firefox.
    this.#measure ??= document.createElement("canvas").getContext("2d");
    this.#measure.font = `${style.fontStyle} ${style.fontWeight} ${style.fontSize} ${style.fontFamily}`;

    const text = field.value.slice(0, start);

    // The canvas ignores the `word-spacing` of the field, added to its spaces.
    const spacesCount = text.match(/ /g)?.length ?? 0;
    const wordSpacing = parseFloat(style.wordSpacing) || 0;

    const textWidth =
      this.#measure.measureText(text).width + spacesCount * wordSpacing;
    const caretLeft = parseFloat(style.paddingLeft) + textWidth - field.scrollLeft;
    const maxLeft = field.clientWidth - this.listboxTarget.offsetWidth;

    this.listboxTarget.style.left = `${Math.max(0, Math.min(caretLeft, maxLeft))}px`;
  }

  #option({ value, label, flag }, index) {
    const option = document.createElement("li");
    option.id = `${this.listboxTarget.id}_${index}`;
    option.setAttribute("role", "option");
    option.dataset.value = value;
    option.dataset.action = "mousedown->search-filters#pick";
    option.dataset.searchFiltersIndexParam = index;
    option.className =
      "flex items-center gap-2 px-2 py-1.5 rounded-field cursor-pointer hover:bg-(--search-filter-color)/10 aria-selected:bg-(--search-filter-color)/15";

    const name = document.createElement("span");
    // A long label wraps rather than being cut.
    name.className = "grow min-w-0";
    name.append(...[this.#flag(flag), label].filter(Boolean));

    // What is inserted in the field.
    const code = document.createElement("code");
    code.className = "text-xs text-(--search-filter-color)";
    code.textContent = value;

    option.append(...[this.#coinLogo(value), name, code].filter(Boolean));

    return option;
  }

  // Hidden from the screen readers, which would read the country name twice:
  // "flag: France, France".
  #flag(flag) {
    if (!flag) return null;

    const emoji = document.createElement("span");
    emoji.setAttribute("aria-hidden", "true");
    emoji.className = "mr-1";
    emoji.textContent = flag;

    return emoji;
  }

  // Decorative: the coin name follows it.
  #coinLogo(value) {
    const path = this.#filter.key === "coins" && this.coinLogosValue[value];
    if (!path) return null;

    const logo = document.createElement("img");
    logo.src = path;
    logo.alt = "";
    logo.className = "w-4 h-4 rounded-full shrink-0";

    return logo;
  }

  #activate(index) {
    this.#options.forEach((option, optionIndex) => {
      option.setAttribute("aria-selected", optionIndex === index);
    });

    this.#activeIndex = index;

    const option = this.#options[index];
    this.inputTarget.setAttribute("aria-activedescendant", option.id);
    option.scrollIntoView({ block: "nearest" });
  }

  #insert(index) {
    const { value } = this.#options[index].dataset;
    const { start, end } = this.#filter;

    // Followed by a space, to type the next filter at once: a space already
    // there is replaced, not doubled.
    const followedBySpace = /\s/.test(this.inputTarget.value.charAt(end));
    const replacedEnd = followedBySpace ? end + 1 : end;

    this.inputTarget.setRangeText(`${value} `, start, replacedEnd, "end");
    this.close();

    // Highlights the filters and searches, as when typing.
    this.#inserting = true;
    this.inputTarget.dispatchEvent(new Event("input", { bubbles: true }));
    this.#inserting = false;
  }
}

// Normalized names matched by the query.
function names({ value, label, aliases = [] }) {
  return [value, label, ...aliases].map(normalize);
}

// Same comparison as `MerchantSearchQuery#normalize_name`: without case,
// accents and punctuation.
function normalize(text) {
  return text
    .normalize("NFD")
    .replace(/\p{Diacritic}/gu, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, "-");
}
