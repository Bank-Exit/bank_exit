import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["otherCategoryWrapper", "otherCategoryInput"];

  displayOrHideOtherCategory(e) {
    if (e.currentTarget.value === "other") {
      this.otherCategoryWrapperTarget.classList.remove("hidden");
      this.otherCategoryInputTarget.focus();
    } else {
      this.otherCategoryWrapperTarget.classList.add("hidden");
      this.otherCategoryInputTarget.value = "";
    }
  }
}
