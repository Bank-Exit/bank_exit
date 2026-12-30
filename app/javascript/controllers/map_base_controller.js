import { Controller } from "@hotwired/stimulus";
import { get } from "@rails/request.js";
import {
  Map,
  Marker,
  Popup,
  ZoomControl,
  TileLayer,
  DivIcon,
  FullscreenControl,
  LatLngBounds,
} from "leaflet";
import "leaflet/gesture_handling";
import { storedGestureHandling } from "controllers/helpers/map_view";

// Longitudes added to the markers, for the world and its copy on each side.
// `worldCopyJump` keeps the center of the view within one world of where it
// started, but the edges of the view show the copies, which Leaflet leaves
// without markers: e.g. Asia, east of the Pacific, or the whole world on each
// side at the smallest zoom.
const WORLD_COPY_OFFSETS = [-360, 0, 360];

// From this zoom level, at city scale, the markers are no longer grouped with
// their neighbours: the chain of clicked clusters stops there.
const UNCLUSTERED_ZOOM = 12;

// Markers closer than this, in pixels, are still clustered from
// `UNCLUSTERED_ZOOM`: they share the same place and would otherwise stack.
const SAME_PLACE_RADIUS = 1;

// Size of the pin of a merchant, in pixels. Its tip is on the merchant.
const PIN_WIDTH = 32;
const PIN_HEIGHT = 43;

// Largest width of the popup, in pixels.
const POPUP_MAX_WIDTH = 320;

// Space kept around the popup, in pixels. The vertical one includes the pin
// and the tip of the popup.
const POPUP_MARGIN = { x: 24, y: 90 };

// Space kept free on the right of the map, then at its bottom, when the
// popup pans it, in pixels: the column of the controls would cover the close
// button. Leaflet has no top right padding.
const POPUP_PADDING_BOTTOM_RIGHT = [56, 5];

// Centering the focused marker would show new ones, on and on around the world:
// the Tab key would never leave the map. Also applies to the clusters.
Marker.setDefaultOptions({ autoPanOnFocus: false });

// Base of the map controllers. Its methods are shared with the subclasses.
export default class MapBaseController extends Controller {
  static targets = ["loader"];
  static values = {
    latitude: { type: Number, default: 45.7831 },
    longitude: { type: Number, default: 3.0824 },
    zoom: { type: Number, default: 5 },
    showAttribution: { type: Boolean, default: true },
    attributionHtml: String,
    gestureHandling: Boolean,
    fetchMarkersUrl: String,
  };

  connect() {
    // Read by the subclasses after `await`, as the controller may have been
    // disconnected (and the map removed) while the merchants were loading.
    this.disconnected = false;

    this.mapOptions = {
      zoomControl: false,
      gestureHandling: this.gestureHandlingEnabled(),
      minZoom: 2,
      maxZoom: 18,
      worldCopyJump: true,
    };

    // Leaflet closes popups on the map `preclick`, which is also fired
    // before the marker `click`: the marker could then never toggle its
    // popup. Clicks on the map close it instead, see `initMap`.
    this.popup = new Popup({
      offset: [0, -PIN_HEIGHT],
      closeOnClick: false,
      autoPanPaddingBottomRight: POPUP_PADDING_BOTTOM_RIGHT,
    });
  }

  disconnect() {
    this.disconnected = true;

    if (this.map) {
      if (this.map.gestureHandling.enabled()) {
        this.map.gestureHandling.disable();
      }

      this.map.remove();
    }
  }

  initMap() {
    this.map = new Map(this.element, this.mapOptions);

    this.map.setView([this.latitudeValue, this.longitudeValue], this.zoomValue);

    this.map.attributionControl.setPrefix(false);

    if (this.showAttributionValue && this.attributionHtmlValue !== "") {
      this.map.attributionControl.addAttribution(this.attributionHtmlValue);
    }

    // Markers clicks do not bubble to the map.
    this.map.on("click", () => this.popup.close());

    this.map.on("keydown", ({ originalEvent }) => {
      if (originalEvent.key === "Tab") this.#skipHiddenMarkers();
    });

    this.addControls();
    // Leaflet credits OpenStreetMap by itself for its tiles.
    new TileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png").addTo(
      this.map,
    );
  }

  addControls() {
    this.map.addControl(new FullscreenControl({ position: "topright" }));
    this.map.addControl(new ZoomControl({ position: "topright" }));
  }

  // Chosen by the visitor in the options of the map.
  gestureHandlingEnabled() {
    return storedGestureHandling(this.gestureHandlingValue);
  }

  // Filters of the merchants: the query string of the page.
  merchantsParams() {
    return new URLSearchParams(window.location.search);
  }

  // Fetches the merchants to display.
  async fetchMerchants() {
    const params = this.merchantsParams();
    const response = await get(`${this.fetchMarkersUrlValue}?${params}`, {
      responseKind: "json",
    });

    if (!response.ok) throw new Error("Error while fetching markers");

    return response.json;
  }

  // Builds the markers of a merchant in the world and in its copies.
  buildMerchantMarkers(merchant) {
    return WORLD_COPY_OFFSETS.map((offset) =>
      this.buildMerchantMarker(merchant, offset),
    );
  }

  // Bounds of the merchants in the world, without its copies.
  merchantsBounds(merchants) {
    return new LatLngBounds(
      merchants.map(({ latitude, longitude }) => [latitude, longitude]),
    );
  }

  // Builds the marker of a merchant, toggling its popup on click.
  buildMerchantMarker(merchant, longitudeOffset = 0) {
    const latitude = merchant.latitude;
    const longitude = merchant.longitude + longitudeOffset;

    const marker = new Marker([latitude, longitude], {
      icon: this.assignMarker(merchant.icon),
      // The hovered marker grows: show it above its neighbors.
      riseOnHover: true,
      merchant,
    });

    marker.on("click", (event) => this.loadPopupContent(event));

    return marker;
  }

  // Builds the `maxClusterRadius` of a `MarkerClusterGroup`. Unlike
  // `disableClusteringAtZoom`, keeps the markers of the same place in a
  // cluster, which `spiderfyOnMaxZoom` spreads on click.
  clusterRadius(radius) {
    return (zoom) => (zoom >= UNCLUSTERED_ZOOM ? SAME_PLACE_RADIUS : radius);
  }

  showLoader() {
    if (this.hasLoaderTarget) {
      this.loaderTarget.classList.remove("hidden");
    }
  }

  hideLoader() {
    if (this.hasLoaderTarget) {
      this.loaderTarget.classList.add("hidden");
    }
  }

  assignMarker(icon, extraClass = "") {
    return new DivIcon({
      html: `
        <div class="custom-pin" aria-label="${icon} icon">
          <svg width="${PIN_WIDTH}" height="${PIN_HEIGHT}" viewBox="0 0 ${PIN_WIDTH} ${PIN_HEIGHT}" xmlns="http://www.w3.org/2000/svg">
            <path d="M16 0C7.16 0 0 7.16 0 16c0 9.9 16 27 16 27s16-17.1 16-27c0-8.84-7.16-16-16-16z" fill="currentColor"/>
            <svg x="6" y="6" width="20" height="20" class="merchant-icon">
              <use href="/map/spritesheet.svg#${icon}"/>
            </svg>
          </svg>
        </div>
      `,
      className: `custom-pin-icon ${extraClass}`,
      iconSize: [PIN_WIDTH, PIN_HEIGHT],
      iconAnchor: [PIN_WIDTH / 2, PIN_HEIGHT],
      popupAnchor: [0, -PIN_HEIGHT],
    });
  }

  async loadPopupContent({ sourceTarget }) {
    const merchant = sourceTarget.options.merchant;

    if (this.popup.isOpen()) {
      this.popup.close();

      // Clicking the marker of the displayed popup only closes it.
      if (this.popupMerchant === merchant) {
        return false;
      }
    }

    this.popupMerchant = merchant;

    const response = await get(merchant.popup_path);

    if (this.disconnected) return;

    // Ignore the response when another marker was clicked meanwhile.
    if (response.ok && this.popupMerchant === merchant) {
      const template = document.createElement("template");
      template.innerHTML = (await response.html).trim();

      if (this.disconnected) return;

      const content = template.content.firstElementChild;
      this.completePopup(content, sourceTarget.getLatLng());

      Object.assign(this.popup.options, this.#popupSize());

      this.popup
        .setLatLng(sourceTarget.getLatLng())
        .setContent(content)
        .openOn(this.map);
    }
  }

  // Completes the content of the popup of the merchant at the given position,
  // before it is displayed. Nothing to add by default.
  completePopup(_content, _latlng) {}

  // On a page already about the merchant, its popup only keeps what fits in the
  // map without scrolling.
  removePopupDetails(content) {
    content
      .querySelectorAll("[data-popup-details]")
      .forEach((element) => element.remove());
  }

  // Leaflet also renders the markers around the view: the focus would be lost
  // on them. The arrow keys move the map to reach them.
  #skipHiddenMarkers() {
    const view = this.element.getBoundingClientRect();
    const markers = this.map
      .getPane("markerPane")
      .querySelectorAll(".leaflet-marker-icon[tabindex]");

    markers.forEach((marker) => {
      const { top, right, bottom, left } = marker.getBoundingClientRect();
      const visible =
        right > view.left &&
        left < view.right &&
        bottom > view.top &&
        top < view.bottom;

      marker.tabIndex = visible ? 0 : -1;
    });
  }

  // Fits the popup in the map, whose size may have changed since the last
  // popup. Leaflet makes the content scroll above `maxHeight`.
  #popupSize() {
    const { x, y } = this.map.getSize();
    const width = Math.min(POPUP_MAX_WIDTH, x - POPUP_MARGIN.x);

    return {
      minWidth: width,
      maxWidth: width,
      maxHeight: y - POPUP_MARGIN.y,
    };
  }
}
