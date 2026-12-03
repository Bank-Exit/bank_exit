import MapBaseController from "controllers/map_base_controller";
import { LatLngBounds } from "leaflet";
import { MarkerClusterGroup } from "leaflet.markercluster";
import { patch } from "@rails/request.js";
import { useIntersection } from "stimulus-use";

export default class MapController extends MapBaseController {
  static values = {
    trackGeolocationInUrl: { type: Boolean, default: true },
    fitBounds: { type: Boolean, default: false },
    refererUrl: String,
  };

  connect() {
    const [, unobserve] = useIntersection(this);
    this.unobserve = unobserve;
    this.showLoader();
  }

  async appear() {
    super.connect();

    this.mapOptions.gestureHandling = this.#forceGestureHandling();

    this.initMap();
    this.unobserve();

    try {
      const merchants = await this.fetchMerchants();
      if (this.disconnected) return;

      this.bitcoinMarkers = new MarkerClusterGroup({
        spiderfyOnMaxZoom: true,
        showCoverageOnHover: false,
        zoomToBoundsOnClick: true,
        chunkedLoading: true,
      });

      this.otherMarkers = new MarkerClusterGroup({
        spiderfyOnMaxZoom: true,
        showCoverageOnHover: false,
        zoomToBoundsOnClick: true,
        maxClusterRadius: 40,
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
        const newPathname = this.#buildNewPathnameForZoom(
          current,
          this.map.getZoom(),
        );

        this.#updatePathname(current, newPathname);
      });

      this.map.on("moveend", (event) => {
        const coordinates = event.target.getBounds().getCenter();
        const current = new URL(window.location.href);
        const newPathname = this.#buildNewPathnameForLatlon(
          current,
          coordinates.lat,
          coordinates.lng,
        );

        this.#updatePathname(current, newPathname);
      });
    }
  }

  disconnect() {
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
    this.map.gestureHandling.toggle();
  }

  #updatePathname(current, newPathname) {
    if (newPathname === undefined) return;

    current.pathname = newPathname;
    window.history.replaceState(null, "", current);

    // Update merchants filter form action
    document.getElementById("merchants_filter").action = current.pathname;

    this.#updateRefererUrl(current.href);
  }

  #buildNewPathnameForZoom(current, newZoom) {
    const pathSplit = current.pathname.split("/");

    // No locale present
    if (pathSplit.length === 5) {
      const [, action, , latitude, longitude] = pathSplit;

      return [action, newZoom, latitude, longitude].join("/");
    }

    // Locale present
    if (pathSplit.length === 6) {
      const [, locale, action, , latitude, longitude] = pathSplit;

      return [locale, action, newZoom, latitude, longitude].join("/");
    }
  }

  #buildNewPathnameForLatlon(current, newLatitude, newLongitude) {
    const pathSplit = current.pathname.split("/");

    // No locale present
    if (pathSplit.length === 5) {
      const [, action, zoom] = pathSplit;

      return [action, zoom, newLatitude, newLongitude].join("/");
    }

    // Locale present
    if (pathSplit.length === 6) {
      const [, locale, action, zoom] = pathSplit;

      return [locale, action, zoom, newLatitude, newLongitude].join("/");
    }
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

  #forceGestureHandling() {
    return localStorage.getItem("force-gesture-handling") === "true";
  }
}
