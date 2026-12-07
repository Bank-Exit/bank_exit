import { Controller } from "@hotwired/stimulus";
import { useIntersection } from "controllers/helpers/intersection";
import { mount } from "pele";

export default class extends Controller {
  static targets = ["diagram", "loader"];

  connect() {
    if (!this.hasDiagramTarget) return;

    this.source = this.diagramTarget.textContent.trim();

    this.observer = useIntersection(this, {
      rootMargin: "200px",
    });
  }

  disconnect() {
    this.observer?.disconnect();
    this.mounted?.destroy();
    this.mounted = null;
  }

  appear() {
    if (this.mounted) return;

    this.diagramTarget.textContent = "";

    try {
      this.mounted = mount(this.diagramTarget, this.source);
    } finally {
      this.loaderTarget.hidden = true;
      this.element.classList.add("is-rendered");
    }
  }
}
