import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = [
    "checkbox",
    "batchIdsInput",
    "batchDestroySubmit",
    "batchEnableSubmit",
  ];

  toggle() {
    this.#updateBatch();
  }

  toggleAll({ target }) {
    this.checkboxTargets.forEach((checkbox) => {
      if (!checkbox.disabled) checkbox.checked = target.checked;
    });

    this.#updateBatch();
  }

  #updateBatch() {
    const ids = this.checkboxTargets
      .filter((checkbox) => checkbox.checked)
      .map((checkbox) => checkbox.value);

    this.batchIdsInputTargets.forEach((input) => {
      input.value = ids.join(",");
    });

    this.batchDestroySubmitTarget.disabled = ids.length === 0;
    this.batchEnableSubmitTarget.disabled = ids.length === 0;
  }
}
