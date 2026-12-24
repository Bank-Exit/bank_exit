import { Controller } from "@hotwired/stimulus";

// Shows the errors of a rejected form: Turbo keeps the scroll position, see
// `turbo_refresh_scroll_tag`, so they would stay above a long form.
export default class extends Controller {
  connect() {
    this.show();
  }

  // Also called after a morph, which keeps the element when the form is
  // rejected again.
  show() {
    // The smooth scroll of the browser can stop halfway while the page loads.
    this.element.scrollIntoView({ behavior: "instant" });
  }
}
