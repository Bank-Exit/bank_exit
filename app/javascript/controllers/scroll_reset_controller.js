import { Controller } from "@hotwired/stimulus";

// Goes back to the top of the scrolled container when its content is replaced
// by Turbo, e.g. from one coin to another in their modal.
export default class extends Controller {
  connect() {
    this.element.parentElement.scrollTop = 0;
  }
}
