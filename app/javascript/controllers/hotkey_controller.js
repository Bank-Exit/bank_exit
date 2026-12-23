// Inspired by https://github.com/basecamp/fizzy/blob/main/app/javascript/controllers/hotkey_controller.js
import { Controller } from "@hotwired/stimulus";
import { isDisabledCharacterKey, isTyping } from "controllers/helpers/hotkeys";

export default class extends Controller {
  static values = {
    preventFocusScroll: { type: Boolean, default: false },
  };

  click(event) {
    if (this.#isClickable && !this.#shouldIgnore(event)) {
      event.preventDefault();

      this.element.focus({
        preventScroll: this.preventFocusScrollValue,
      });

      this.element.click();
    }
  }

  #shouldIgnore(event) {
    return (
      event.defaultPrevented ||
      isTyping(event) ||
      isDisabledCharacterKey(event) ||
      // A closed modal stays in the page.
      this.element.closest("dialog:not([open])") ||
      (event.key === "Escape" &&
        (document.querySelector("[popover]:popover-open") ||
          document.querySelector("dialog[open]")))
    );
  }

  get #isClickable() {
    return getComputedStyle(this.element).pointerEvents !== "none";
  }
}
