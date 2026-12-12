import { Controller } from "@hotwired/stimulus";

// Marks the link of the table of contents to the section being read: the last
// heading above `offset` pixels from the top of the window.
export default class extends Controller {
  static targets = ["sidebar"];
  static values = {
    offset: {
      type: Number,
      default: 120,
    },
  };

  #sections = [];
  #current = null;
  #ticking = false;

  connect() {
    this.#sections = [...this.sidebarTarget.querySelectorAll('a[href^="#"]')]
      .map((link) => ({ link, heading: this.#headingOf(link) }))
      .filter(({ heading }) => heading);

    window.addEventListener("scroll", this.#onScroll, { passive: true });

    this.#update();
  }

  disconnect() {
    window.removeEventListener("scroll", this.#onScroll);
  }

  #onScroll = () => {
    if (this.#ticking) return;

    this.#ticking = true;

    requestAnimationFrame(() => {
      this.#update();
      this.#ticking = false;
    });
  };

  #update() {
    const link = this.#sections[this.#currentIndex()]?.link ?? null;
    if (link === this.#current) return;

    this.#current?.removeAttribute("aria-current");
    link?.setAttribute("aria-current", "location");
    this.#current = link;

    if (link) this.#reveal(link);
  }

  // At the bottom of the page, a short last section never reaches the offset.
  #currentIndex() {
    const bottom = window.scrollY + window.innerHeight;
    const atBottom = bottom >= document.documentElement.scrollHeight - 2;
    if (atBottom) return this.#sections.length - 1;

    return this.#sections.findLastIndex(
      ({ heading }) => heading.getBoundingClientRect().top <= this.offsetValue,
    );
  }

  #headingOf(link) {
    return document.getElementById(decodeURIComponent(link.hash.slice(1)));
  }

  // Scrolls the sidebar, not the page, when the table of contents is longer
  // than the screen.
  #reveal(link) {
    const sidebar = this.sidebarTarget.getBoundingClientRect();
    const box = link.getBoundingClientRect();

    if (box.top < sidebar.top) {
      this.sidebarTarget.scrollTop -= sidebar.top - box.top;
    } else if (box.bottom > sidebar.bottom) {
      this.sidebarTarget.scrollTop += box.bottom - sidebar.bottom;
    }
  }
}
