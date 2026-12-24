import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["field"];

  connect() {
    this.element.querySelectorAll("button").forEach((chip) => {
      const selected = chip.getAttribute("aria-pressed") === "true";
      // The browser can restore a value, e.g. when going back to the page.
      this.#display(chip, selected || this.#inputFor(chip).value !== "");
    });
  }

  toggle({ currentTarget: chip }) {
    const displayed = chip.getAttribute("aria-pressed") !== "true";

    this.#display(chip, displayed);
    if (displayed) this.#inputFor(chip).focus();
  }

  #display(chip, displayed) {
    const field = this.#fieldFor(chip);

    chip.setAttribute("aria-pressed", displayed);
    field.classList.toggle("hidden", !displayed);
    // Not submitted while hidden, but its value is kept.
    field.querySelectorAll("input").forEach((input) => {
      input.disabled = !displayed;
    });
  }

  #fieldFor(chip) {
    return this.fieldTargets.find((field) => field.dataset.role === chip.value);
  }

  #inputFor(chip) {
    return this.#fieldFor(chip).querySelector("input:not([type=hidden])");
  }
}
