SELECT
    schemaname AS table_schema,
    relname AS table_name,
    PG_SIZE_PRETTY(PG_RELATION_SIZE(relid)) AS data_size
FROM
    pg_catalog.pg_statio_user_tables
ORDER BY
    table_schema,
    PG_RELATION_SIZE(relid) DESC;