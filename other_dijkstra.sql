
SELECT a.vertex_id_nearest as source, b.vertex_id_nearest as target
FROM cbsa_vertex_nearest a
CROSS JOIN cbsa_vertex_nearest b;




WITH start AS (
  SELECT topo.source -- could also be topo.target
  FROM osm_routing.us_2po_4pgr as topo
  ORDER BY topo.geom_way <-> ST_SetSRID(
    ST_MakePoint(-121.92518733980016,36.6234834225312),
  4326)
  LIMIT 1
),
-- find the nearest vertex to the destination longitude/latitude in Yosemite National Park
destination AS (
  SELECT topo.source --could also be topo.target
  FROM osm_routing.us_2po_4pgr as topo
  ORDER BY topo.geom_way <-> ST_SetSRID(
    ST_MakePoint(-74.01375912519038,40.702386964630804),
  4326)
  LIMIT 1
)
-- use Dijsktra and join with the geometries
SELECT ST_Union(geom_way), max(agg_cost) as geom
--SELECT *
FROM pgr_dijkstra('
    SELECT id,
         source,
         target,
        cost,
        reverse_cost,
        x1,
        y1,
        x2,
        y2
        FROM osm_routing.us_2po_4pgr as e,
    (SELECT ST_Expand(ST_Extent(geom_way),0.1) as box FROM osm_routing.us_2po_4pgr as b
        WHERE b.source = '|| (SELECT source FROM start) ||'
        OR b.source = ' || (SELECT source FROM destination) || ') as box WHERE e.geom_way && box.box'
    ,
    array(SELECT source FROM start),
    array(SELECT source FROM destination),
    directed := true) AS di
JOIN   osm_routing.us_2po_4pgr AS pt
  ON   di.edge = pt.id;




-- Without bounding box



WITH start AS (
  SELECT topo.source -- could also be topo.target
  FROM osm_routing.mainroads_net as topo
  ORDER BY topo.geom_way <-> ST_SetSRID(
    ST_MakePoint(-121.92518733980016,36.6234834225312),
  4326)
  LIMIT 1
),
-- find ten verticies
destination AS (
  SELECT topo.source
  FROM osm_routing.mainroads_net as topo
  LIMIT 10
)
-- use Dijsktra and join with the geometries
SELECT ST_Union(geom_way), max(agg_cost) as geom
-- SELECT *
FROM pgr_dijkstra('SELECT * FROM osm_routing.mainroads_net',
    array(SELECT source FROM start),
    array(SELECT source FROM destination),
    directed := true) AS di
JOIN   osm_routing.mainroads_net AS pt
  ON   di.edge = pt.id;