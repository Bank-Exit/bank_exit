import { Controller } from "@hotwired/stimulus";

// Opens the share sheet of the device. Without one, as on most desktop
// browsers, dispatches `share:unsupported` for another controller, such as
// `clipboard`, to copy the link instead.
export default class extends Controller {
  static values = {
    title: String,
    text: String,
    url: String,
  };

  async share() {
    const data = {
      title: this.titleValue,
      text: this.textValue,
      url: this.urlValue,
    };

    if (!navigator.canShare?.(data)) {
      this.dispatch("unsupported");
      return;
    }

    try {
      await navigator.share(data);
    } catch (error) {
      // The visitor closed the share sheet.
      if (error.name !== "AbortError") throw error;
    }
  }
}
