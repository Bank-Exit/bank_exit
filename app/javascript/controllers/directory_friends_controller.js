import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  connect() {
    this.storageKey = "hide-directory-friends";

    // Kept so that `disconnect` removes the same function.
    this.toggleHandler = this.#toggle.bind(this);
    this.element.addEventListener("toggle", this.toggleHandler, false);

    if (this.storageKey in localStorage) {
      if (this.element.hasAttribute("open")) {
        this.element.removeAttribute("open");
      }
    }
  }

  disconnect() {
    this.element.removeEventListener("toggle", this.toggleHandler, false);
  }

  #toggle() {
    if (this.element.open) {
      localStorage.removeItem(this.storageKey);
    } else {
      localStorage.setItem(this.storageKey, true);
    }
  }
}
