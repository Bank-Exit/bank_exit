import { Controller } from "@hotwired/stimulus";
import { useDebounce } from "controllers/helpers/debounce";

export default class extends Controller {
  static targets = ["query", "category", "country"];
  static debounces = ["submit"];

  connect() {
    useDebounce(this, { wait: 400 });
  }

  submit(_e) {
    const formData = new FormData(this.element);

    if (this.queryTarget.value.length == 0) {
      formData.delete("query");
    }

    if (this.hasCategoryTarget && this.categoryTarget.value == "") {
      formData.delete("category");
    }

    if (this.hasCountryTarget && this.countryTarget.value == "") {
      formData.delete("country");
    }

    const params = new URLSearchParams(formData);
    const url = new URL(this.element.action + "?" + params);

    // Through Turbo, so that going back and forward restores the search.
    Turbo.navigator.history.push(url);

    this.element.requestSubmit();
  }
}
