import AutocompleteController from "controllers/autocomplete_controller";
import {
  LOCATE_OPTIONS,
  hidePositionStatus,
  showPositionStatus,
} from "controllers/helpers/position_status";

export default class extends AutocompleteController {
  static targets = [
    "position",
    "positionWrapper",
    "positionStatus",
    "latitude",
    "longitude",
    "detailedSteps",
    "submit",
    "localTab",
  ];
  static values = { positionStrings: Object };

  connect() {
    super.connect();

    if ("geolocation" in navigator) {
      this.positionWrapperTarget.hidden = false;
    }

    this.restorePreferences();
  }

  select() {
    sessionStorage.setItem("myLocation", this.inputTarget.value);

    // The navigation apps leave the site: they open on a click only.
    if (this.localTabTarget.checked) {
      this.element.requestSubmit();
    }
  }

  restorePreferences() {
    const location = sessionStorage.getItem("myLocation");

    if (location) {
      this.inputTarget.value = location;
    }

    // The position is not stored: the browser gives it again.
    if (sessionStorage.getItem("myPosition") === "true" && !this.positionWrapperTarget.hidden) {
      this.positionTarget.checked = true;
      this.#locate();
    }

    if (sessionStorage.getItem("detailedSteps") === "true") {
      this.detailedStepsTarget.checked = true;
    }
  }

  togglePosition() {
    if (this.positionTarget.checked) {
      sessionStorage.setItem("myPosition", "true");
      this.#locate();
    } else {
      sessionStorage.setItem("myPosition", "false");
      this.#forgetPosition();
    }
  }

  disableInputs() {
    this.inputTarget.disabled = true;
    this.#toggleSubmits(false);
  }

  enableInputs() {
    if (!this.positionTarget.checked) {
      this.inputTarget.disabled = false;
    }

    this.#toggleSubmits(true);
  }

  rememberDetailedStepsChoice() {
    sessionStorage.setItem("detailedSteps", this.detailedStepsTarget.checked);
  }

  #locate() {
    this.inputTarget.disabled = true;
    this.#toggleSubmits(false);
    this.#showStatus("locating");

    navigator.geolocation.getCurrentPosition(
      ({ coords }) => this.#rememberPosition(coords),
      () => this.#failLocating(),
      LOCATE_OPTIONS,
    );
  }

  #rememberPosition({ latitude, longitude }) {
    // Unchecked while the browser was locating.
    if (!this.positionTarget.checked) return;

    this.latitudeTarget.value = latitude;
    this.longitudeTarget.value = longitude;
    this.#showStatus("located");
    this.#toggleSubmits(true);
  }

  #failLocating() {
    if (!this.positionTarget.checked) return;

    this.positionTarget.checked = false;
    sessionStorage.setItem("myPosition", "false");
    this.#forgetPosition();
    this.#showStatus("error");
  }

  #forgetPosition() {
    this.latitudeTarget.value = "";
    this.longitudeTarget.value = "";
    hidePositionStatus(this.positionStatusTarget);
    this.inputTarget.disabled = false;
    this.#toggleSubmits(true);
  }

  // Once the itinerary is computed, the server shows the start address.
  #showStatus(status) {
    showPositionStatus(
      this.positionStatusTarget,
      status,
      this.positionStringsValue[status],
    );
  }

  #toggleSubmits(enabled) {
    this.submitTargets.forEach((submit) => {
      submit.disabled = !enabled;
    });
  }
}
