import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["addItem", "template"];

  addAssociation(e) {
    e.preventDefault();

    const content = this.templateTarget.innerHTML.replaceAll(
      "TEMPLATE_RECORD",
      Date.now().toString(),
    );
    this.addItemTarget.insertAdjacentHTML("beforebegin", content);
  }

  removeAssociation(e) {
    e.preventDefault();

    const item = e.target.closest(".nested-fields");
    item.querySelector("input[name*='_destroy']").value = 1;
    item.classList.add("hidden");
  }
}
