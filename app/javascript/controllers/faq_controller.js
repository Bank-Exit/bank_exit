import { Controller } from "@hotwired/stimulus";

// Opens the question targeted by the anchor of the URL: the browser only
// scrolls to it.
export default class extends Controller {
  connect() {
    this.openTarget();
  }

  openTarget() {
    const id = decodeURIComponent(window.location.hash.slice(1));
    const question = id && document.getElementById(id);

    if (!(question instanceof HTMLDetailsElement)) return;

    question.open = true;
    // The smooth scroll of the browser can stop halfway while the page loads.
    question.scrollIntoView({ behavior: "instant" });
  }
}
