import { Controller } from "@hotwired/stimulus";

const STORAGE_KEY = "has-shortcuts";

export default class extends Controller {
  connect() {
    const enabled = localStorage.getItem(STORAGE_KEY) === "true";
    this.element.classList.toggle("has-shortcuts", enabled);
  }

  toggleKeyboardNav(event) {
    if (this.#shouldIgnore(event)) return;

    const enabled = this.element.classList.toggle("has-shortcuts");
    localStorage.setItem(STORAGE_KEY, enabled);
  }

  // Shift + H types a capital H in text fields.
  #shouldIgnore(event) {
    return (
      event.defaultPrevented ||
      event.target.closest("input:not([type='checkbox']), textarea, select") ||
      event.target.isContentEditable
    );
  }
}
