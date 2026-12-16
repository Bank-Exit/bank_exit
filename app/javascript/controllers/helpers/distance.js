// Largest distance of a merchant shown as near the visitor, in meters.
export const NEARBY_DISTANCE = 10000;

// Rounded to 10 m, the shorter distances would read "1,000 m".
const SHORTEST_DISTANCE_IN_KILOMETERS = 995;

// e.g. "350 m" or "1.2 km", in the language of the page.
export function formatDistance(meters) {
  const { lang } = document.documentElement;

  if (meters < SHORTEST_DISTANCE_IN_KILOMETERS) {
    return new Intl.NumberFormat(lang, {
      style: "unit",
      unit: "meter",
      maximumFractionDigits: 0,
      roundingIncrement: 10,
    }).format(meters);
  }

  return new Intl.NumberFormat(lang, {
    style: "unit",
    unit: "kilometer",
    maximumFractionDigits: 1,
  }).format(meters / 1000);
}

// Fills the `{distance}` of the text of a badge rendered by the server.
export function fillDistance(badge, meters) {
  const text = badge.querySelector("[data-distance]");

  text.textContent = text.textContent.replace(
    "{distance}",
    formatDistance(meters),
  );
}
