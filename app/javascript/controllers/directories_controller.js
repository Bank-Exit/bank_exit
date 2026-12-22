import AutocompleteController from "controllers/autocomplete_controller";
import {
  LOCATE_OPTIONS,
  hidePositionStatus,
  showPositionStatus,
} from "controllers/helpers/position_status";

const LOCATION_FIELDS = [
  "city",
  "department",
  "region",
  "country",
  "continent",
  "world",
  "aroundMe",
];

// About 100 m: enough to find the city, without sending the exact position.
const POSITION_DECIMALS = 3;

export default class extends AutocompleteController {
  static targets = [
    "form",
    ...LOCATION_FIELDS,
    "aroundMeWrapper",
    "positionStatus",
    "geocoderDetails",
  ];

  static values = { positionStrings: Object };

  static debounces = ["search", "submit", "deliveryZoneChanged"];

  // "latitude,longitude", sent in a header: see `sendPosition`.
  #position = null;

  connect() {
    super.connect();

    if (!("geolocation" in navigator)) return;

    this.aroundMeWrapperTarget.hidden = false;

    // The position is not in the URL: the browser gives it again.
    if (this.aroundMeTarget.checked) {
      this.#locate();
    }
  }

  get inputTarget() {
    return this.cityTarget;
  }

  deliveryZoneChanged(event) {
    // The current zone still applies, as in the URL, until another is chosen.
    if (this.#isUnselectedCity(event.target)) return;
    if (this.#isClearedCity(event.target)) return;

    const selectedField = event.target.dataset.directoriesTarget;

    LOCATION_FIELDS.filter((field) => field !== selectedField).forEach(
      (field) => this.resetField(field),
    );

    if (selectedField === "aroundMe" && this.aroundMeTarget.checked) {
      this.#locate();
      return;
    }

    this.#forgetPosition();
    this.submit(event);
  }

  submit(event) {
    // Submitted once the browser gives the position.
    if (event.target === this.aroundMeTarget && this.aroundMeTarget.checked) {
      return;
    }

    if (this.#isUnselectedCity(event.target)) return;

    this.#submitForm();
  }

  // Out of the URL, the position does not reach the history, the shared links
  // and the logs of the proxies and of the server. Listened on the document:
  // Turbo submits the pagination and display links, which keep the filters,
  // with a form added to the body.
  sendPosition(event) {
    const { url, fetchOptions } = event.detail;
    const directoriesPath = new URL(this.formTarget.action).pathname;

    if (!this.#position || url.pathname !== directoriesPath) return;

    fetchOptions.headers["X-My-Position"] = this.#position;
  }

  resetField(field) {
    const target = this[`${field}Target`];

    switch (target.type) {
      case "checkbox":
        target.checked = false;
        break;
      case "select-one":
        target.selectedIndex = 0;
        break;

      default:
        target.value = "";
    }
  }

  isSelectedSuggestion() {
    return [...this.datalistTarget.options].some(
      (option) => option.value === this.cityTarget.value,
    );
  }

  #isUnselectedCity(field) {
    return (
      field === this.cityTarget &&
      field.value !== "" &&
      !this.isSelectedSuggestion()
    );
  }

  // Typed without selecting a suggestion, then erased.
  #isClearedCity(field) {
    return (
      field === this.cityTarget &&
      field.value === "" &&
      this.#hasOtherZoneThanCity()
    );
  }

  #hasOtherZoneThanCity() {
    return LOCATION_FIELDS.filter((field) => field !== "city").some((field) => {
      const target = this[`${field}Target`];

      return target.type === "checkbox" ? target.checked : target.value !== "";
    });
  }

  #submitForm() {
    // A city typed without selecting a suggestion, next to the current zone.
    if (this.#hasOtherZoneThanCity()) this.resetField("city");

    const params = new URLSearchParams(
      [...new FormData(this.formTarget)].filter(([, value]) => value),
    );

    const url = new URL(this.formTarget.action);
    url.search = params.toString();

    // Through Turbo, so that going back and forward restores the filters. The
    // same filters, e.g. located again on reload, would add a history entry.
    if (url.href !== window.location.href) {
      Turbo.navigator.history.push(url);
    }

    this.formTarget.requestSubmit();
  }

  #locate() {
    this.geocoderDetailsTarget.textContent = "";
    this.#showStatus("locating");

    navigator.geolocation.getCurrentPosition(
      ({ coords }) => this.#rememberPosition(coords),
      () => this.#failLocating(),
      LOCATE_OPTIONS,
    );
  }

  #rememberPosition({ latitude, longitude }) {
    // Unchecked while the browser was locating.
    if (!this.aroundMeTarget.checked) return;

    this.#position = [latitude, longitude]
      .map((coordinate) => coordinate.toFixed(POSITION_DECIMALS))
      .join(",");
    this.#hideStatus();
    this.#submitForm();
  }

  #failLocating() {
    if (!this.aroundMeTarget.checked) return;

    this.aroundMeTarget.checked = false;
    this.#forgetPosition();
    this.#showStatus("error");
    // The other delivery zones were reset when checking it.
    this.#submitForm();
  }

  #forgetPosition() {
    this.#position = null;
    this.#hideStatus();
    this.geocoderDetailsTarget.textContent = "";
  }

  // Once located, the server shows the location.
  #showStatus(status) {
    showPositionStatus(
      this.positionStatusTarget,
      status,
      this.positionStringsValue[status],
    );
  }

  #hideStatus() {
    hidePositionStatus(this.positionStatusTarget);
  }
}
