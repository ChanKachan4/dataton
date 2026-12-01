CREATE DATABASE IF NOT EXISTS yambda_bronze;

CREATE TABLE IF NOT EXISTS yambda_bronze.listens
(
	uid UInt32,
	item_id UInt32,
	timestamp UInt32,
	is_organic UInt8,
	played_ratio_pct UInt16,
	track_length_seconds UInt32
) 
ENGINE = MergeTree
ORDER BY (uid, timestamp);

CREATE TABLE IF NOT EXISTS yambda_bronze.likes
(
	uid UInt32,
	item_id UInt32,
	timestamp UInt32,
	is_organic UInt8
)
ENGINE = MergeTree
ORDER BY (uid, timestamp);

CREATE TABLE IF NOT EXISTS yambda_bronze.dislikes AS yambda.bronze_likes;
CREATE TABLE IF NOT EXISTS yambda_bronze.unlikes AS yambda.bronze_likes;
CREATE TABLE IF NOT EXISTS yambda_bronze.undislikes AS yambda.bronze_likes;

CREATE TABLE IF NOT EXISTS yambda_bronze.embeddings
(
	item_id UInt32,
	embed Array(Float32),
	normalized_embed Array(Float32)
)
ENGINE = MergeTree
ORDER BY item_id;


INSERT INTO yambda_bronze.likes
SELECT uid, item_id, timestamp, is_organic
FROM file('yambda/flat/500m/likes.parquet', Parquet);

INSERT INTO yambda_bronze.dislikes
SELECT uid, item_id, timestamp, is_organic
FROM file('yambda/flat/500m/likes.parquet', Parquet);

INSERT INTO yambda_bronze.unlikes
SELECT uid, item_id, timestamp, is_organic
FROM file('yambda/flat/500m/likes.parquet', Parquet);

INSERT INTO yambda_bronze.undislikes
SELECT uid, item_id, timestamp, is_organic
FROM file('yambda/flat/500m/likes.parquet', Parquet);

INSERT INTO yambda_bronze.listens
SELECT uid, item_id, timestamp, is_organic, played_ratio_pct, track_length_seconds
FROM file('yambda/flat/500m/listens.parquet', Parquet);