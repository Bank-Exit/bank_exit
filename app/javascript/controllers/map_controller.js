import MapBaseController from "controllers/map_base_controller";
import { LatLngBounds } from "leaflet";
import { MarkerClusterGroup } from "leaflet.markercluster";
import { patch } from "@rails/request.js";
import { useIntersection } from "controllers/helpers/intersection";

export default class MapController extends MapBaseController {
  static values = {
    trackGeolocationInUrl: { type: Boolean, default: true },
    fitBounds: { type: Boolean, default: false },
    refererUrl: String,
  };

  connect() {
    this.observer = useIntersection(this);
    this.showLoader();
  }

  async appear() {
    super.connect();

    this.initMap();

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
        const marker = this.buildMerchantMarker(merchant);

        if (this.#isBitcoinOnly(merchant)) {
          this.bitcoinMarkers.addLayer(marker);
        } else {
          this.otherMarkers.addLayer(marker);
        }
      });

      this.map.addLayer(this.bitcoinMarkers);
      this.map.addLayer(this.otherMarkers);

      this.bounds = new LatLngBounds(this.bitcoinMarkers.getBounds());
      this.bounds.extend(this.otherMarkers.getBounds());

      if (this.#forceFitBounds() && this.bounds.isValid()) {
        this.map.fitBounds(this.bounds, { maxZoom: 14 });
      }
    } catch (error) {
      console.error("Failed to load map data:", error);
    } finally {
      this.hideLoader();
    }

    if (this.trackGeolocationInUrlValue) {
      this.map.on("zoomend", () => {
        const current = new URL(window.location.href);
        const newPathname = this.#buildPathname(current, {
          zoom: this.map.getZoom(),
        });

        this.#updatePathname(current, newPathname);
      });

      this.map.on("moveend", (event) => {
        const coordinates = event.target.getBounds().getCenter();
        const current = new URL(window.location.href);
        const newPathname = this.#buildPathname(current, {
          latitude: coordinates.lat,
          longitude: coordinates.lng,
        });

        this.#updatePathname(current, newPathname);
      });
    }
  }

  disconnect() {
    this.observer.disconnect();
    this.bitcoinMarkers?.clearLayers();
    this.otherMarkers?.clearLayers();

    super.disconnect();
  }

  toggleFitBounds({ detail: { checked } }) {
    if (checked && this.bounds?.isValid()) {
      this.map.fitBounds(this.bounds, { maxZoom: 14 });
    }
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

  #updatePathname(current, newPathname) {
    if (newPathname === undefined) return;

    current.pathname = newPathname;
    window.history.replaceState(null, "", current);

    // Filtering must keep the displayed position
    document
      .querySelectorAll("#merchants_filter, #coins_filter")
      .forEach((form) => {
        form.action = current.pathname;
      });

    this.#updateRefererUrl(current.href);
  }

  // Replaces the given coordinates in a "/map/:zoom/:lat/:lon"
  // or "/:locale/map/:zoom/:lat/:lon" pathname. They are added
  // to the short "/:locale/map" pathname, which has none yet.
  #buildPathname(current, { zoom, latitude, longitude }) {
    const match = current.pathname.match(
      /^((?:\/[a-z]{2})?\/map)(?:\/([^/]+)\/([^/]+)\/([^/]+))?\/?$/,
    );
    if (!match) return;

    const [
      ,
      prefix,
      currentZoom = this.zoomValue,
      currentLatitude = this.latitudeValue,
      currentLongitude = this.longitudeValue,
    ] = match;

    return [
      prefix,
      zoom ?? currentZoom,
      latitude ?? currentLatitude,
      longitude ?? currentLongitude,
    ].join("/");
  }

  #updateRefererUrl(value) {
    patch(this.refererUrlValue, {
      body: {
        map_referer_url: value,
      },
    });
  }

  #isBitcoinOnly(merchant) {
    return (
      !merchant.coins.includes("monero") && !merchant.coins.includes("june")
    );
  }

  #forceFitBounds() {
    return (
      this.fitBoundsValue || localStorage.getItem("force-fit-bounds") === "true"
    );
  }
}
