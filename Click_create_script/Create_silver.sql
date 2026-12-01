DROP TABLE yambda_silver.dislikes;
DROP TABLE yambda_silver.unlikes;
DROP TABLE yambda_silver.undislikes;


CREATE TABLE IF NOT EXISTS yambda_silver.likes
ENGINE = MergeTree ORDER BY (uid, timestamp) AS
SELECT uid, item_id, timestamp, toBool(is_organic) AS is_organic
FROM yambda_bronze.likes
LIMIT 1 BY uid, item_id, timestamp;

CREATE TABLE IF NOT EXISTS yambda_silver.dislikes
ENGINE = MergeTree ORDER BY (uid, timestamp) AS
SELECT uid, item_id, timestamp, toBool(is_organic) AS is_organic
FROM yambda_bronze.dislikes
LIMIT 1 BY uid, item_id, timestamp;

CREATE TABLE IF NOT EXISTS yambda_silver.unlikes
ENGINE = MergeTree ORDER BY (uid, timestamp) AS
SELECT uid, item_id, timestamp, toBool(is_organic) AS is_organic
FROM yambda_bronze.unlikes
LIMIT 1 BY uid, item_id, timestamp;

CREATE TABLE IF NOT EXISTS yambda_silver.undislikes
ENGINE = MergeTree ORDER BY (uid, timestamp) AS
SELECT uid, item_id, timestamp, toBool(is_organic) AS is_organic
FROM yambda_bronze.undislikes
LIMIT 1 BY uid, item_id, timestamp;

CREATE TABLE yambda_silver.listens
(
    uid UInt32, item_id UInt32, timestamp UInt32,
    is_organic Bool,
    played_ratio_pct UInt16,
    is_overplayed Bool,
    track_length_seconds UInt32
)
ENGINE = MergeTree ORDER BY (uid, timestamp);

INSERT INTO yambda_silver.listens
SELECT uid, item_id, timestamp,
       toBool(is_organic),
       played_ratio_pct,
       played_ratio_pct > 100,
       track_length_seconds
FROM yambda_bronze.listens
GROUP BY uid, item_id, timestamp, is_organic, played_ratio_pct, track_length_seconds
SETTINGS max_bytes_before_external_group_by = 3000000000;