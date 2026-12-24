import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["step", "wallet"];

  connect() {
    this.refresh();
  }

  refresh() {
    this.stepTargets.forEach((step) => {
      const section = this.element.querySelector(step.hash);
      step.toggleAttribute("data-complete", this.#isComplete(section));
    });

    this.walletTargets.forEach((wallet) => this.#refreshWallet(wallet));
  }

  // An address without its coin would be rejected: only show and submit it
  // when the coin is checked.
  #refreshWallet(wallet) {
    const coin = this.element.querySelector(`#${wallet.dataset.coin}-option`);
    const address = wallet.querySelector("input[name$='[public_address]']");

    wallet.classList.toggle("hidden", !coin.checked);
    address.disabled = !coin.checked;
  }

  #isComplete(section) {
    const fields = [...section.querySelectorAll("[required]")].filter(
      (field) => !field.closest(".hidden"),
    );
    const coins = [...section.querySelectorAll("input[name$='[coins][]']")];

    return (
      fields.every((field) => field.value.trim() !== "") &&
      (coins.length === 0 || coins.some((coin) => coin.checked))
    );
  }
}
