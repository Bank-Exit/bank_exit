import { Controller } from "@hotwired/stimulus";

// Downloads the form action file after a confirmation in the Turbo
// confirm modal. Attach it to a `button_to` form, with Turbo disabled.
//
// Turbo cannot handle the download itself: it submits forms with `fetch`,
// which never saves a file. The browser follows the action URL instead,
// with its query string that a native GET form submission would drop.
export default class extends Controller {
  static values = { confirm: String };

  async start(event) {
    event.preventDefault();

    const confirmed = await Turbo.config.forms.confirm(
      this.confirmValue,
      this.element,
    );
    if (!confirmed) return;

    window.location.assign(this.element.action);
  }
}
