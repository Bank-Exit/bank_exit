import MapBaseController from "controllers/map_base_controller";
import { FeatureGroup } from "leaflet";
import { MarkerClusterGroup } from "leaflet.markercluster";

export default class MapEmbedController extends MapBaseController {
  static values = {
    gestureHandling: { type: Boolean, default: true },
    fitBounds: { type: Boolean, default: true },
    useClusters: { type: Boolean, default: true },
    defaultFilters: String,
  };

  async connect() {
    this.showLoader();
    super.connect();

    this.initMap();

    if (this.useClustersValue) {
      this.markers = new MarkerClusterGroup({
        spiderfyOnMaxZoom: true,
        showCoverageOnHover: false,
        zoomToBoundsOnClick: true,
        chunkedLoading: true,
        maxClusterRadius: this.clusterRadius(80),
      });
    } else {
      this.markers = new FeatureGroup();
    }

    try {
      const merchants = await this.fetchMerchants();
      if (this.disconnected) return;

      merchants.forEach((merchant) => {
        this.buildMerchantMarkers(merchant).forEach((marker) => {
          this.markers.addLayer(marker);
        });
      });

      if (this.showAttributionValue) {
        this.map.attributionControl.addAttribution(`${merchants.length} 📍`);
      }

      this.map.addLayer(this.markers);

      if (this.fitBoundsValue) {
        this.map.fitBounds(this.merchantsBounds(merchants), { maxZoom: 15 });
      }
    } catch (error) {
      console.error("Failed to load map data:", error);
    } finally {
      this.hideLoader();
    }
  }

  // Adds the default filters missing from the URL of the embedding site.
  merchantsParams() {
    return `${super.merchantsParams()}&${this.defaultFiltersValue}`;
  }

  // Set by the embedding site. The `localStorage` is not read, as browsers may
  // deny its access in an iframe.
  gestureHandlingEnabled() {
    return this.gestureHandlingValue;
  }

  disconnect() {
    this.markers.clearLayers();

    super.disconnect();
  }
}
