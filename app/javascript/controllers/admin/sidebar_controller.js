import { Controller } from "@hotwired/stimulus";

const COOKIE = "admin_sidebar_expanded";
const ONE_YEAR = 60 * 60 * 24 * 365;

// Remembers whether the sidebar is expanded. It is a cookie, so that the server
// renders the right width at once.
export default class extends Controller {
  static targets = ["toggle"];

  // A page restored from the Turbo cache can have an older state.
  connect() {
    this.toggleTarget.checked = document.cookie
      .split("; ")
      .includes(`${COOKIE}=true`);
  }

  save() {
    const expanded = this.toggleTarget.checked;

    document.cookie = `${COOKIE}=${expanded}; path=/; max-age=${ONE_YEAR}; samesite=lax`;
  }
}
