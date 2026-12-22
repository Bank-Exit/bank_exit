import { CircleMarker, GeoJSON, LatLngBounds } from "leaflet";
import MapBaseController from "controllers/map_base_controller";
import { featuresByIds } from "controllers/helpers/topojson";

// Outlines of the countries, from Natural Earth (public domain).
const COUNTRIES_URL =
  "https://cdn.jsdelivr.net/npm/world-atlas@2.0.2/countries-50m.json";

// The view ignores the areas smaller than this share of the largest one: it
// shows metropolitan France rather than the world with French Guiana.
const MIN_VISIBLE_AREA_SHARE = 0.2;

const ZONE_CLASS = "map-delivery-zone";

// Share of the view the visitor can move the map by, in each direction.
const MOVE_MARGIN = 0.25;

const MAP_OPTIONS = {
  // With a finger, moving the map would prevent from scrolling the page.
  dragging: window.matchMedia("(pointer: fine)").matches,
  maxBoundsViscosity: 1,
  worldCopyJump: false,
  keyboard: false,
  boxZoom: false,
  doubleClickZoom: false,
  pinchZoom: false,
  scrollWheelZoom: false,
};

export default class MapDeliveryZonesController extends MapBaseController {
  static values = { zones: Array };

  async connect() {
    super.connect();
    Object.assign(this.mapOptions, MAP_OPTIONS);

    const outlines = await this.#loadOutlines();
    if (this.disconnected) return;

    if (outlines.length === 0) {
      this.element.hidden = true;
      return;
    }

    this.element.replaceChildren();
    this.initMap();
    this.#showOutlines(outlines);
  }

  // Nothing to control: the zoom is locked.
  addControls() {}

  gestureHandlingEnabled() {
    return false;
  }

  // Without the zones which could not be loaded.
  async #loadOutlines() {
    const results = await Promise.allSettled(
      this.zonesValue.map((zone) => this.#loadOutline(zone)),
    );

    return results
      .filter(({ status }) => status === "fulfilled")
      .map(({ value }) => value);
  }

  async #loadOutline({ outline, countries, bounds }) {
    const features = outline
      ? [{ type: "Feature", properties: {}, geometry: outline }]
      : await this.#fetchCountries(countries);

    if (features.length === 0) throw new Error("Unknown delivery zone");

    return { features, bounds: bounds ?? this.#visibleBounds(features) };
  }

  async #fetchCountries(ids) {
    // Shared by the zones, which are loaded at the same time.
    this.countriesRequest ??= fetch(COUNTRIES_URL).then((response) => {
      if (!response.ok) throw new Error("Error while fetching the countries");
      return response.json();
    });

    return featuresByIds(await this.countriesRequest, "countries", ids);
  }

  #showOutlines(outlines) {
    const features = outlines.flatMap((outline) => outline.features);

    new GeoJSON(features, {
      style: { className: ZONE_CLASS },
      interactive: false,
      pointToLayer: (_feature, latlng) =>
        new CircleMarker(latlng, { radius: 12 }),
    }).addTo(this.map);

    const bounds = new LatLngBounds([]);
    outlines.forEach((outline) => bounds.extend(outline.bounds));

    this.#fitZones(bounds);
    this.map.on("resize", () => this.#fitZones(bounds));
  }

  #fitZones(bounds) {
    // The previous limits would prevent from reaching the new view.
    this.map.setMaxBounds(null);
    this.map.fitBounds(bounds, {
      maxZoom: 12,
      padding: [16, 16],
      animate: false,
    });
    this.map.setMaxBounds(this.map.getBounds().pad(MOVE_MARGIN));
  }

  #visibleBounds(features) {
    const areas = features
      .flatMap(({ geometry }) => this.#outerRings(geometry))
      .map((ring) => new LatLngBounds(GeoJSON.coordsToLatLngs(ring)));

    const largestSize = Math.max(...areas.map((area) => this.#size(area)));
    const bounds = new LatLngBounds([]);

    areas
      .filter(
        (area) => this.#size(area) >= largestSize * MIN_VISIBLE_AREA_SHARE,
      )
      .forEach((area) => bounds.extend(area));

    return bounds;
  }

  #outerRings({ type, coordinates }) {
    switch (type) {
      case "Polygon":
        return [coordinates[0]];
      case "MultiPolygon":
        return coordinates.map(([outerRing]) => outerRing);
      default:
        return [[coordinates]];
    }
  }

  // In square degrees: only used to compare areas.
  #size(bounds) {
    return (
      (bounds.getEast() - bounds.getWest()) *
      (bounds.getNorth() - bounds.getSouth())
    );
  }
}
