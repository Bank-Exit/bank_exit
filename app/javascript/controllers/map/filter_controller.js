import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  connect() {
    this.handleSubmitStart = this.#handleSubmitStart.bind(this);

    this.handleSubmitEnd = this.#handleSubmitEnd.bind(this);

    this.element.addEventListener("turbo:submit-start", this.handleSubmitStart);
    this.element.addEventListener("turbo:submit-end", this.handleSubmitEnd);
  }

  disconnect() {
    this.element.removeEventListener(
      "turbo:submit-start",
      this.handleSubmitStart,
    );
    this.element.removeEventListener("turbo:submit-end", this.handleSubmitEnd);
  }

  #updateBrowserUrl() {
    const newParams = new URLSearchParams();

    // The form data only holds the checked boxes.
    for (const [key, value] of new FormData(this.element)) {
      if (value.trim() === "") continue;

      if (key.endsWith("[]")) {
        newParams.append(key, value);
      } else {
        // Set once: the category select and its quick checkboxes give the
        // same value.
        newParams.set(key, value);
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
  }

  // Synchronize checked quick category input
  // with select category option to reflect selection
  syncSelectCategories(e) {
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

  #handleSubmitEnd(event) {
    if (!event.detail.success) return;

    this.#updateBrowserUrl();
    this.dispatch("mapCollapsed");
  }
}
