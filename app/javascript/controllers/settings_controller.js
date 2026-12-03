import { Controller } from "@hotwired/stimulus";
import { isTyping } from "controllers/helpers/hotkeys";

const STORAGE_KEY = "has-shortcuts";

// Shift + H enables the single character shortcuts and shows their hints.
export default class extends Controller {
  connect() {
    const enabled = localStorage.getItem(STORAGE_KEY) === "true";
    this.element.classList.toggle("has-shortcuts", enabled);
  }

  toggleKeyboardNav(event) {
    if (event.defaultPrevented || isTyping(event)) return;

    const enabled = this.element.classList.toggle("has-shortcuts");
    localStorage.setItem(STORAGE_KEY, enabled);
  }
}
