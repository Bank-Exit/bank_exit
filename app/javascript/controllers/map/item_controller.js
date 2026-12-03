import MapBaseController from "controllers/map_base_controller";

export default class MapItemController extends MapBaseController {
  static values = {
    merchant: { type: Object },
    marker: { type: String },
  };

  connect() {
    super.connect();
    super._initMap();

    this.marker = this.buildMerchantMarker(this.merchantValue);
    this.marker.addTo(this.map);

    this.marker.fire("click");
    this.map.fitBounds([this.marker.getLatLng()], { maxZoom: 15 });
  }
}
