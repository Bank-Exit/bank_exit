// Options of `navigator.geolocation.getCurrentPosition`, in the forms which
// locate the visitor.
export const LOCATE_OPTIONS = { timeout: 10000, maximumAge: 60000 };

// Status of the geolocation => classes of its alert, rendered by
// `application/_position_status.html.erb`.
const STATUS_CLASSES = {
  locating: ["alert-info", "animate-pulse"],
  located: ["alert-success"],
  error: ["alert-error"],
};

export function showPositionStatus(alert, status, text) {
  alert.classList.remove(...Object.values(STATUS_CLASSES).flat());
  alert.classList.add(...STATUS_CLASSES[status]);
  alert.textContent = text;
  alert.hidden = false;
}

export function hidePositionStatus(alert) {
  alert.hidden = true;
  alert.textContent = "";
}
