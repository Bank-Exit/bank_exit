// View of the map when it loads, chosen in its options: "merchants" fits
// them, "visitor" locates the visitor, "keep" shows the view of the URL.
const MAP_VIEW_KEY = "map-view";

// Lock of the map while scrolling the page, chosen in its options.
const GESTURE_HANDLING_KEY = "force-gesture-handling";

// "/map/:zoom/:lat/:lon", e.g. from a shared link.
const COORDINATES_PATHNAME = /\/map(?:\/[^/]+){3}\/?$/;

// Before the choice of the view, a checkbox could only fit the merchants.
const LEGACY_FIT_BOUNDS_KEY = "force-fit-bounds";

// The default view, set in the admin, applies until the visitor chooses one. It
// does not move the map away from the coordinates of the URL.
export function storedMapView(defaultView) {
  if (localStorage.getItem(LEGACY_FIT_BOUNDS_KEY) === "true") {
    storeMapView("merchants");
  }
  localStorage.removeItem(LEGACY_FIT_BOUNDS_KEY);

  const view = localStorage.getItem(MAP_VIEW_KEY);
  if (view) return view;

  return COORDINATES_PATHNAME.test(window.location.pathname)
    ? "keep"
    : defaultView;
}

export function storeMapView(view) {
  localStorage.setItem(MAP_VIEW_KEY, view);
}

// The default value applies until the visitor changes the option.
export function storedGestureHandling(defaultValue) {
  const enabled = localStorage.getItem(GESTURE_HANDLING_KEY);

  return enabled === null ? defaultValue : enabled === "true";
}

export function storeGestureHandling(enabled) {
  localStorage.setItem(GESTURE_HANDLING_KEY, enabled);
}
