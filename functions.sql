CREATE OR REPLACE FUNCTION osm_routing.nearest_vertex_point(
    vertex_table TEXT,
    point_geom GEOMETRY
) RETURNS BIGINT LANGUAGE plpgsql AS $BODY$
DECLARE result BIGINT;
BEGIN
    EXECUTE FORMAT(
        'SELECT id FROM osm_routing.%I ORDER BY geom_vertex <-> $1 LIMIT 1',
        vertex_table
    ) USING point_geom INTO result;
    RETURN result;
END
$BODY$ ;

