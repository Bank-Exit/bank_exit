import MapBaseController from "controllers/map_base_controller";
import { FeatureGroup } from "leaflet";
import { MarkerClusterGroup } from "leaflet.markercluster";

export default class MapEmbedController extends MapBaseController {
  static values = {
    gestureHandling: { type: Boolean, default: true },
    fitBounds: { type: Boolean, default: true },
    useClusters: { type: Boolean, default: true },
  };

  async connect() {
    this.showLoader();
    super.connect();

    this.mapOptions["gestureHandling"] = this.gestureHandlingValue;

    super._initMap();

    if (this.useClustersValue) {
      this.markers = new MarkerClusterGroup({
        spiderfyOnMaxZoom: true,
        showCoverageOnHover: false,
        zoomToBoundsOnClick: true,
        chunkedLoading: true,
      });
    } else {
      this.markers = new FeatureGroup();
    }

    try {
      const body = await this.fetchMerchants();

      body.forEach((data) => {
        this.markers.addLayer(this.buildMerchantMarker(data));
      });

      if (this.showAttributionValue) {
        this.map.attributionControl.addAttribution(`${body.length} 📍`);
      }

      this.map.addLayer(this.markers);

      if (this.fitBoundsValue) {
        this.map.fitBounds(this.markers.getBounds(), {
          maxZoom: 15,
        });
      }

      this.hideLoader();
    } catch (error) {
      console.error("Failed to load map data:", error);
      this.hideLoader();
    }
  }

  disconnect() {
    this.markers.clearLayers();

    super.disconnect();
  }
}
