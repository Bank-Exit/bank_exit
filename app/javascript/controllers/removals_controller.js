import { Controller } from "@hotwired/stimulus";
import { isTyping } from "controllers/helpers/hotkeys";

export default class extends Controller {
  static targets = ["close"];

  static values = {
    disappear: { type: Boolean, default: true },
    focus: { type: Boolean, default: false },
  };

  #previousFocus = null;

  // The flash is inserted far from the focus: when it answers an action of
  // the user, the focus moves to its close button, then comes back.
  connect() {
    if (!this.focusValue || !this.hasCloseTarget) return;

    this.#previousFocus = document.activeElement;
    this.closeTarget.focus();
  }

  remove() {
    const hadFocus = this.element.contains(document.activeElement);

    this.element.remove();

    if (hadFocus) this.#restoreFocus();
  }

  forceRemove(e) {
    e.preventDefault();

    this.element.classList.add("fade-out");

    // Without animation (reduced motion), `animationend` never fires.
    if (this.element.getAnimations().length === 0) this.remove();
  }

  // Escape closes the newest flash with a close button, wherever the focus
  // is. Listened during the capture: it goes before the `Escape` hotkeys,
  // such as the back links, which ignore the prevented events.
  closeOnEscape(e) {
    if (this.#shouldIgnore(e) || !this.#isNewestClosable) return;

    this.forceRemove(e);
  }

  #shouldIgnore(event) {
    return (
      event.defaultPrevented ||
      isTyping(event) ||
      document.querySelector("[popover]:popover-open") !== null ||
      document.querySelector("dialog[open]") !== null
    );
  }

  // Flashes are prepended: the newest is the first one of its container.
  get #isNewestClosable() {
    const newestClose = this.element.parentElement?.querySelector(
      "[data-removals-target='close']",
    );

    return this.element.contains(newestClose);
  }

  #restoreFocus() {
    if (this.#previousFocus?.isConnected) this.#previousFocus.focus();
  }
}
