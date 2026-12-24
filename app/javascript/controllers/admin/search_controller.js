import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "controllers/helpers/debounce";

export default class extends Controller {
  static debounces = ["submit"];

  connect() {
    useDebounce(this, { wait: 400 });
  }

  submit() {
    const fields = [...new FormData(this.element)];
    const url = new URL(this.element.action);
    url.search = new URLSearchParams(fields.filter(([, value]) => value));

    // Through Turbo, so that going back and forward restores the search.
    Turbo.navigator.history.push(url);

    this.element.requestSubmit();
  }
}
