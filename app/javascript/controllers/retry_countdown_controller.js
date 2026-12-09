import { Controller } from "@hotwired/stimulus";

// Counts down the seconds before the next attempt of a sync step,
// then shows that the attempt is running.
export default class extends Controller {
  static targets = ["seconds", "waiting", "running"];
  static values = { at: String };

  connect() {
    this.#update();
    this.timer = setInterval(() => this.#update(), 1000);
  }

  disconnect() {
    clearInterval(this.timer);
  }

  #update() {
    const seconds = Math.max(
      Math.ceil((new Date(this.atValue) - Date.now()) / 1000),
      0,
    );

    this.secondsTarget.textContent = seconds;
    this.waitingTarget.hidden = seconds === 0;
    this.runningTarget.hidden = seconds > 0;

    if (seconds === 0) clearInterval(this.timer);
  }
}
