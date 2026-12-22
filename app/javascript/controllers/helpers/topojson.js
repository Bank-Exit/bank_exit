import { feature } from "topojson-client";

// GeoJSON features of the `objectName` areas with one of the given ids.
export function featuresByIds(topology, objectName, ids) {
  return topology.objects[objectName].geometries
    .filter(({ id }) => ids.includes(id))
    .map((area) => {
      const { geometry, ...rest } = feature(topology, area);
      const coordinates = unwrapLongitudes(geometry.coordinates);

      return { ...rest, geometry: { ...geometry, coordinates } };
    });
}

// Continues beyond 180° the areas crossing the antimeridian, e.g. Russia:
// jumping from 180° to -180° would draw a line across the whole map.
function unwrapLongitudes(coordinates) {
  const isRing = typeof coordinates[0][0] === "number";
  if (!isRing) return coordinates.map(unwrapLongitudes);

  let offset = 0;

  return coordinates.map(([longitude, latitude], index) => {
    if (index > 0) {
      const gap = longitude - coordinates[index - 1][0];
      if (gap > 180) offset -= 360;
      if (gap < -180) offset += 360;
    }

    return [longitude + offset, latitude];
  });
}
