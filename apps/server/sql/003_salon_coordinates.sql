UPDATE salons
SET data = salons.data || jsonb_build_object(
  'latitude', points.latitude,
  'longitude', points.longitude
)
FROM (VALUES
  ('s0', 44.8241, 20.4591),
  ('s1', 44.8048, 20.4693),
  ('s2', 44.8452, 20.4099),
  ('s3', 44.8192, 20.4152)
) AS points(id, latitude, longitude)
WHERE salons.id = points.id
  AND (salons.data->>'latitude' IS NULL OR salons.data->>'longitude' IS NULL);
