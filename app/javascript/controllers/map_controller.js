import MapBaseController from "controllers/map_base_controller";
import { Circle, LatLng, Tooltip } from "leaflet";
import { MarkerClusterGroup } from "leaflet.markercluster";
import { LocateControl } from "leaflet/locate_control";
import {
  NEARBY_DISTANCE,
  fillDistance,
  formatDistance,
} from "controllers/helpers/distance";
import { storedMapView, storeMapView } from "controllers/helpers/map_view";
import { patch } from "@rails/request.js";
import { useIntersection } from "controllers/helpers/intersection";

// Located visitor, kept when the map is replaced by the filters: "centered"
// when the replaced map was centered on the visitor, "active" otherwise.
// Forgotten by a page visit, which fires `turbo:load` unlike the streams: the
// visitor would be located again, without asking, when back to the map.
let locateState = null;
document.addEventListener("turbo:load", () => {
  locateState = null;
});

// In milliseconds, instead of the 10 seconds of Leaflet: the first position
// can take longer, e.g. through a VPN.
const LOCATE_TIMEOUT = 30000;

// "/map" or "/:locale/map", followed by the view of the map in the "keep"
// view: "/:zoom/:lat/:lon".
const MAP_PATHNAME = /^((?:\/[a-z]{2})?\/map)(?:\/[^/]+\/[^/]+\/[^/]+)?\/?$/;

// In pixels: a zoom rounds the center to the pixel, a few meters away.
const CENTERED_ON_VISITOR_TOLERANCE = 2;

export default class MapController extends MapBaseController {
  static targets = ["locateDenied", "locateUnavailable"];
  static values = {
    trackGeolocationInUrl: { type: Boolean, default: true },
    fitBounds: { type: Boolean, default: false },
    defaultView: { type: String, default: "keep" },
    refererUrl: String,
    locateStrings: Object,
    nearbyRadiusLabel: String,
  };

  connect() {
    this.observer = useIntersection(this);
    this.showLoader();
  }

  async appear() {
    super.connect();

    this.initMap();
    this.#addLocateControl();

    try {
      const merchants = await this.fetchMerchants();
      if (this.disconnected) return;

      this.bitcoinMarkers = new MarkerClusterGroup({
        spiderfyOnMaxZoom: true,
        showCoverageOnHover: false,
        zoomToBoundsOnClick: true,
        chunkedLoading: true,
        maxClusterRadius: this.clusterRadius(80),
      });

      this.otherMarkers = new MarkerClusterGroup({
        spiderfyOnMaxZoom: true,
        showCoverageOnHover: false,
        zoomToBoundsOnClick: true,
        maxClusterRadius: this.clusterRadius(40),
      });

      merchants.forEach((merchant) => {
        const group = this.#isBitcoinOnly(merchant)
          ? this.bitcoinMarkers
          : this.otherMarkers;

        this.buildMerchantMarkers(merchant).forEach((marker) => {
          group.addLayer(marker);
        });
      });

      this.map.addLayer(this.bitcoinMarkers);
      this.map.addLayer(this.otherMarkers);

      this.bounds = this.merchantsBounds(merchants);

      if (this.fitBoundsValue || this.#currentView() === "merchants") {
        this.#fitMerchants();
      }
    } catch (error) {
      console.error("Failed to load map data:", error);
    } finally {
      this.hideLoader();
    }

    // Also fired after a zoom.
    this.map.on("moveend", () => this.#syncPathname());
    // The "keep" view comes from the URL, already given to the referer by the
    // server. The other views remove it, e.g. from a shared link.
    if (this.#currentView() !== "keep") this.#syncPathname();
  }

  disconnect() {
    this.observer.disconnect();
    this.bitcoinMarkers?.clearLayers();
    this.otherMarkers?.clearLayers();

    super.disconnect();
  }

  changeView({ detail: { view } }) {
    if (view === "merchants") {
      // Following, the locate control would center on the visitor again.
      if (this.visitorPosition) this.locateControl.stopFollowing();
      this.#fitMerchants();
    } else if (view === "visitor") {
      this.#centerOnVisitor();
    }

    this.#syncPathname();
  }

  toggleGestureHandling() {
    // Without map yet, the option is read when it appears.
    if (!this.map) return;

    if (this.gestureHandlingEnabled()) {
      this.map.gestureHandling.enable();
    } else {
      this.map.gestureHandling.disable();
    }
  }

  #currentView() {
    return storedMapView(this.defaultViewValue);
  }

  // Follows the visitor until they move the map. Only on the maps whose view
  // gives the translations.
  #addLocateControl() {
    if (!this.hasLocateStringsValue || !("geolocation" in navigator)) return;

    const control = new LocateControl({
      position: "topright",
      strings: {
        ...this.locateStringsValue,
        popup: (data) => this.#locatePopupContent(data),
      },
      // Shows the merchants near the visitor, instead of the accuracy circle.
      getLocationBounds: ({ latlng }) => this.#nearbyBounds(latlng),
      locateOptions: { timeout: LOCATE_TIMEOUT },
      // The compass would ask iOS visitors for another permission.
      showCompass: false,
      // A cached position is shown again without `locatelocationfound`: the
      // circle and the list would stay empty once reactivated.
      cacheLocation: false,
      onLocationError: ({ code }) => this.#showLocateError(code),
    });
    control.addTo(this.map);
    this.locateControl = control;

    // For the list of the merchants, see `map/nearby_controller.js`.
    this.map.on("locateactivate", () => {
      locateState = "active";
    });
    // The plugin ignores the timeouts while following, to keep the last
    // position: without any, the button would spin forever, e.g. when the
    // browser has no location service.
    this.map.on("locationtimeout", ({ error }) => {
      if (this.visitorPosition) return;

      control.stop();
      this.#showLocateError(error.code);
    });
    this.map.on("locatelocationfound", ({ latlng }) => {
      this.visitorPosition = latlng;
      this.#drawNearbyCircle(latlng);
      this.dispatch("located", {
        target: window,
        detail: { latitude: latlng.lat, longitude: latlng.lng },
      });
    });
    this.map.on("locatedeactivate", () => {
      // Also deactivated when the map is replaced, e.g. by a filter: the new
      // map locates the visitor again, and the list keeps the position. The
      // URL does not have the centered view.
      if (this.disconnected) {
        if (this.#centeredOnVisitor()) locateState = "centered";
        return;
      }

      locateState = null;
      this.visitorPosition = null;
      this.nearbyCircle?.remove();
      this.nearbyRadiusLabel?.remove();
      this.nearbyCircle = null;
      this.nearbyRadiusLabel = null;
      this.dispatch("unlocated", { target: window });
    });

    const view = this.#currentView();
    if (view === "visitor") {
      control.start();
      return;
    }
    if (!locateState) return;

    // Read before `start`, which sets it again.
    const centered = locateState === "centered";
    control.start();
    // Keeps the view of the replaced map, given by the URL, or the merchants.
    if (!centered || view === "merchants") control.stopFollowing();
  }

  // Square around the area of the merchants shown as near the visitor:
  // `toBounds` takes the length of its side.
  #nearbyBounds(latlng) {
    return latlng.toBounds(NEARBY_DISTANCE * 2);
  }

  // Area of the merchants shown as near the visitor, with its radius on its
  // northern edge. Styled by the theme, see `.map-nearby-circle`.
  #drawNearbyCircle(latlng) {
    const labelLatLng = new LatLng(
      this.#nearbyBounds(latlng).getNorth(),
      latlng.lng,
    );

    if (this.nearbyCircle) {
      this.nearbyCircle.setLatLng(latlng);
      this.nearbyRadiusLabel.setLatLng(labelLatLng);
      return;
    }

    this.nearbyCircle = new Circle(latlng, {
      radius: NEARBY_DISTANCE,
      className: "map-nearby-circle",
      // The markers inside stay clickable.
      interactive: false,
    }).addTo(this.map);

    this.nearbyRadiusLabel = new Tooltip(labelLatLng, {
      permanent: true,
      direction: "center",
      className: "map-nearby-radius",
      content: this.nearbyRadiusLabelValue.replace(
        "{distance}",
        formatDistance(NEARBY_DISTANCE),
      ),
    }).addTo(this.map);
  }

  // Shows the distance to the visitor, when located and near the merchant.
  completePopup(content, latlng) {
    const badge = content.querySelector("[data-nearby-distance]");
    if (!badge || !this.visitorPosition) return;

    const distance = this.visitorPosition.distanceTo(latlng);
    if (distance > NEARBY_DISTANCE) return;

    fillDistance(badge, distance);
    badge.hidden = false;
  }

  // The popups of the map are styled for the merchants, whose content brings
  // its own margins and colors: plain text would touch the edges, under the
  // close button, in the dark Leaflet text color.
  #locatePopupContent({ distance, unit }) {
    const content = document.createElement("p");
    content.className = "py-3 pr-12 pl-4 text-sm text-base-content";
    content.textContent = this.locateStringsValue.popup
      .replace("{distance}", distance)
      .replace("{unit}", unit);

    return content;
  }

  // The visitor can fix a refused permission. An unavailable position or a
  // timeout comes from the location service of the browser, which may be
  // missing or blocked by a VPN.
  #showLocateError(code) {
    const denied = code === GeolocationPositionError.PERMISSION_DENIED;
    // Otherwise each map would show the error again when it loads.
    if (denied && this.#currentView() === "visitor") storeMapView("keep");

    const template = denied
      ? this.locateDeniedTarget
      : this.locateUnavailableTarget;
    const flash = template.content.firstElementChild.cloneNode(true);

    document.getElementById("flashes")?.prepend(flash);
  }

  // Gives the view of the map to the URL, the referer and the filters in the
  // "keep" view only, which loads the map from the URL: the other views
  // remove it.
  #syncPathname() {
    if (!this.map || !this.trackGeolocationInUrlValue) return;

    const current = new URL(window.location.href);
    const match = current.pathname.match(MAP_PATHNAME);
    if (!match) return;

    const [, prefix] = match;
    let pathname = prefix;

    if (this.#currentView() === "keep") {
      // Located, the view would give the position of the visitor, or a close
      // one, to the server and its logs: the URL keeps the previous view until
      // the map moves once the locate control is stopped. The locate control
      // is available in every view.
      if (this.visitorPosition) return;

      const { lat, lng } = this.map.getCenter();
      pathname = [prefix, this.map.getZoom(), lat, lng].join("/");
    }

    this.#updatePathname(current, pathname);
  }

  #updatePathname(current, newPathname) {
    if (newPathname === current.pathname) return;

    current.pathname = newPathname;
    // Through Turbo, which keeps its state in the entry: without it, going back
    // to the map from another page would only change the URL.
    Turbo.navigator.history.replace(current);

    // Filtering must keep the displayed position
    document
      .querySelectorAll("#merchants_filter, #coins_filter")
      .forEach((form) => {
        form.action = current.pathname;
      });

    this.#updateRefererUrl(current.href);
  }

  #updateRefererUrl(value) {
    patch(this.refererUrlValue, {
      body: {
        map_referer_url: value,
      },
    });
  }

  // Centered by the locate control, until the visitor moves the map. A zoom
  // keeps the center.
  #centeredOnVisitor() {
    if (!this.visitorPosition) return false;

    const center = this.map.getSize().divideBy(2);
    const position = this.map.latLngToContainerPoint(this.visitorPosition);

    return position.distanceTo(center) < CENTERED_ON_VISITOR_TOLERANCE;
  }

  #isBitcoinOnly(merchant) {
    return (
      !merchant.coins.includes("monero") && !merchant.coins.includes("june")
    );
  }

  #fitMerchants() {
    if (this.bounds?.isValid()) {
      this.map.fitBounds(this.bounds, { maxZoom: 14 });
    }
  }

  // Located, the visitor may have moved the map since.
  #centerOnVisitor() {
    if (!this.locateControl) return;

    if (this.visitorPosition) {
      this.map.fitBounds(this.#nearbyBounds(this.visitorPosition));
    } else {
      this.locateControl.start();
    }
  }
}
