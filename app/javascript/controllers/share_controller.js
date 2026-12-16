import { Controller } from "@hotwired/stimulus";

// Opens the share sheet of the device. Without one, as on most desktop
// browsers, lets the `mailto:` link open a new email and shows its envelope.
export default class extends Controller {
  static targets = ["mailIcon"];
  static values = {
    title: String,
    text: String,
    url: String,
  };

  connect() {
    this.mailIconTarget.classList.toggle("hidden", this.#canShare);
  }

  async share(event) {
    if (!this.#canShare) return;

    event.preventDefault();

    try {
      await navigator.share(this.#data);
    } catch (error) {
      // The visitor closed the share sheet.
      if (error.name !== "AbortError") throw error;
    }
  }

  get #canShare() {
    return navigator.canShare?.(this.#data) ?? false;
  }

  get #data() {
    return {
      title: this.titleValue,
      text: this.textValue,
      url: this.urlValue,
    };
  }
}
