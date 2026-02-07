CREATE OR REPLACE VIEW osm_routing.mainroads_net AS
SELECT
    id,
    source,
    target,
    cost,
    reverse_cost,
    x1,
    y1,
    x2,
    y2,
    osm_name AS name,
    km AS length_km,
    geom_way
FROM
    osm_routing.us_2po_4pgr
WHERE
    clazz NOT IN (41, 42, 43);

-- DROP VIEW osm_routing.mainroads_net_vertex CASCADE;
CREATE MATERIALIZED VIEW osm_routing.mainroads_net_vertex AS
WITH
    id_list AS (
        SELECT
            source AS id
        FROM
            osm_routing.mainroads_net
        UNION
        SELECT
            target AS id
        FROM
            osm_routing.mainroads_net
    )
SELECT
    vx.*
FROM
    id_list
    JOIN osm_routing.us_2po_vertex vx ON (id_list.id = vx.id)
WITH
    data;