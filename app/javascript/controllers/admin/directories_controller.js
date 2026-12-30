import { Controller } from "@hotwired/stimulus";
import Sortable from "sortablejs";
import { patch } from "@rails/request.js";

export default class extends Controller {
  connect() {
    this.sortable = new Sortable(this.element, {
      animation: 150,
      handle: ".handle",
      onEnd: this.#updatePosition.bind(this),
    });
  }

  disconnect() {
    this.sortable.destroy();
  }

  #updatePosition(e) {
    if (e.newIndex === e.oldIndex) {
      return;
    }

    // The directories of the other tab or hidden by the filters have a position
    // too: take the one of the row which was there, not the index.
    const replacedRow =
      e.newIndex > e.oldIndex
        ? e.item.previousElementSibling
        : e.item.nextElementSibling;
    const newPosition = Number(replacedRow.dataset.position);

    patch(e.item.dataset.updateUrl, {
      responseKind: "turbo-stream",
      body: JSON.stringify({
        directory: { position: newPosition },
      }),
    });
  }
}
