import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["input"];
  static classes = ["highlight"];

  connect() {
    this.handleSubmitStart = this.#handleSubmitStart.bind(this);

    this.handleSubmitEnd = this.#handleSubmitEnd.bind(this);

    this.handleChange = this.#handleChange.bind(this);

    this.element.addEventListener("turbo:submit-start", this.handleSubmitStart);
    this.element.addEventListener("turbo:submit-end", this.handleSubmitEnd);
    // A single listener on the form, so that `disconnect` can remove it.
    this.element.addEventListener("change", this.handleChange);

    this.inputTargets.forEach((input) => {
      if (input.type !== "checkbox") {
        this.updateBackground(input);
      }
    });
  }

  disconnect() {
    this.element.removeEventListener(
      "turbo:submit-start",
      this.handleSubmitStart,
    );
    this.element.removeEventListener("turbo:submit-end", this.handleSubmitEnd);
    this.element.removeEventListener("change", this.handleChange);
  }

  #handleChange({ target }) {
    if (this.inputTargets.includes(target) && target.type !== "checkbox") {
      this.updateBackground(target);
    }
  }

  #updateBrowserUrl() {
    const form = this.element;
    const formData = new FormData(form);
    const newParams = new URLSearchParams();

    for (const [key, value] of formData.entries()) {
      const inputs = Array.from(
        form.querySelectorAll(`[name="${CSS.escape(key)}"]`),
      );
      const isArrayField = key.endsWith("[]");

      const matchingInput = inputs.find((input) => input.value === value);
      if (!matchingInput) continue;

      const isCheckbox = matchingInput.type === "checkbox";
      const isChecked = isCheckbox ? matchingInput.checked : true;
      const isFilled = value !== null && value.toString().trim() !== "";
      const isDefaultBlank = matchingInput.tagName === "SELECT" && value === "";

      if (isChecked && isFilled && !isDefaultBlank) {
        if (isArrayField) {
          newParams.append(key, value);
        } else {
          newParams.set(key, value);
        }
      }
    }

    const url = new URL(window.location.href);
    url.search = newParams.toString();

    // Through Turbo, so that going back and forward restores the filters.
    Turbo.navigator.history.push(url);

    this.#updateDownloadForm(url.search);
  }

  // The download of the merchants exports the filtered ones. Its button
  // (`button_to`) is not rendered when no merchant is found.
  #updateDownloadForm(search) {
    const downloadForm = document.getElementById("download_merchants")?.form;
    if (!downloadForm) return;

    const baseUrl = downloadForm.action.split("?")[0];
    downloadForm.action = `${baseUrl}${search}`;
  }

  // Synchronize select category option with quick
  // checkbox categories to reflect selection
  syncQuickCategories(e) {
    document.querySelectorAll('input[name="category"]').forEach((element) => {
      element.checked = false;
    });

    const currentCategory = e.target.value;
    const quickCategory = document.querySelector(
      `input[name="category"][value="${currentCategory}"]`,
    );

    if (quickCategory) {
      quickCategory.checked = true;
    }

    const select = document.querySelector('select[name="category"]');
    this.updateBackground(select);
  }

  // Synchronize checked quick category input
  // with select category option to reflect selection
  syncSelectCategories(e) {
    const select = document.querySelector('select[name="category"]');

    if (e.target.checked) {
      document.querySelectorAll('input[name="category"]').forEach((element) => {
        element.checked = false;
      });

      const currentCategory = e.target.value;
      document.querySelector(`option[value="${currentCategory}"]`).selected =
        true;

      e.target.checked = true;
    } else {
      document.querySelector(
        'select[name="category"] option[value=""]',
      ).selected = true;
    }

    this.updateBackground(select);
  }

  updateBackground(select) {
    if (select.value === "" || select.value == null) {
      select.classList.remove(...this.highlightClasses);
    } else {
      select.classList.add(...this.highlightClasses);
    }
  }

  submit() {
    this.element.requestSubmit();
  }

  clear(event) {
    event.preventDefault();

    const form = this.element;

    form.reset();

    form.querySelectorAll("input, textarea, select").forEach((field) => {
      if (field.type === "checkbox" || field.type === "radio") {
        field.checked = false;
      } else if (field.tagName === "SELECT") {
        field.selectedIndex = 0;
        this.updateBackground(field);
      } else if (
        field.type !== "button" &&
        field.type !== "submit" &&
        field.type !== "reset"
      ) {
        field.value = "";
      }
    });

    this.element.requestSubmit();
  }

  // Close the filters modal as soon as the search starts: the browser gives the
  // focus back to the button that opened it, which the morphing keeps.
  #handleSubmitStart() {
    this.element.closest("dialog")?.close();
  }

  #handleSubmitEnd() {
    this.#updateBrowserUrl();
    this.dispatch("mapCollapsed");
  }
}
