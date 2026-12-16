import { Controller } from "@hotwired/stimulus";
import { LatLng } from "leaflet";
import { NEARBY_DISTANCE, fillDistance } from "controllers/helpers/distance";
import { afterStreamRender } from "controllers/helpers/stream_render";

// Highlights the merchants of the list near the visitor, located by the map,
// and dims the others. The position stays in the browser.
export default class MapNearbyController extends Controller {
  static targets = ["merchant", "badge"];

  // Before `connect`: the targets are connected first.
  initialize() {
    this.position = null;
  }

  connect() {
    // The list is morphed by the filters and the pagination: the marks added
    // here are removed.
    this.removeStreamListener = afterStreamRender(() => this.#markAll());
  }

  disconnect() {
    this.removeStreamListener();
  }

  located({ detail: { latitude, longitude } }) {
    this.position = new LatLng(latitude, longitude);
    this.#markAll();
  }

  unlocated() {
    this.position = null;
    this.#markAll();
  }

  merchantTargetConnected(merchant) {
    this.#mark(merchant);
  }

  #markAll() {
    this.merchantTargets.forEach((merchant) => this.#mark(merchant));
  }

  #mark(merchant) {
    const slot = merchant.querySelector("[data-nearby-slot]");
    const distance = this.#distanceTo(merchant);
    const nearby = distance !== null && distance <= NEARBY_DISTANCE;

    slot.replaceChildren();
    slot.hidden = !nearby;
    merchant.classList.toggle("opacity-50", this.position !== null && !nearby);

    if (nearby) slot.append(this.#badge(distance));
  }

  // @return [Number, null] in meters, `null` without position
  #distanceTo(merchant) {
    const { latitude, longitude } = merchant.dataset;
    if (this.position === null || !latitude || !longitude) return null;

    return this.position.distanceTo(new LatLng(latitude, longitude));
  }

  #badge(distance) {
    const badge = this.badgeTarget.content.firstElementChild.cloneNode(true);
    fillDistance(badge, distance);

    return badge;
  }
}
