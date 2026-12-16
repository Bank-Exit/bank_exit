// View of the map when it loads, chosen in its options: "merchants" fits
// them, "visitor" locates the visitor, "keep" shows the view of the URL.
const MAP_VIEW_KEY = "map-view";

// Before the choice of the view, a checkbox could only fit the merchants.
const LEGACY_FIT_BOUNDS_KEY = "force-fit-bounds";

export function storedMapView() {
  if (localStorage.getItem(LEGACY_FIT_BOUNDS_KEY) === "true") {
    storeMapView("merchants");
  }
  localStorage.removeItem(LEGACY_FIT_BOUNDS_KEY);

  return localStorage.getItem(MAP_VIEW_KEY) ?? "keep";
}

export function storeMapView(view) {
  localStorage.setItem(MAP_VIEW_KEY, view);
}
