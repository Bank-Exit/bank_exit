import MapBaseController from "controllers/map_base_controller";

export default class MapItemController extends MapBaseController {
  static values = {
    merchant: { type: Object },
    marker: { type: String },
    inPage: { type: Boolean, default: false },
  };

  connect() {
    super.connect();
    this.initMap();

    this.marker = this.buildMerchantMarker(this.merchantValue);
    this.marker.addTo(this.map);

    if (!this.inPageValue) this.marker.fire("click");
    this.map.fitBounds([this.marker.getLatLng()], { maxZoom: 15 });
  }

  completePopup(content) {
    this.removePopupDetails(content);
  }

  gestureHandlingEnabled() {
    return this.inPageValue || super.gestureHandlingEnabled();
  }
}
