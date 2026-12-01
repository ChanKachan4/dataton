# Проверка на дубликаты по 3 атрибутам (uid, item_id, timestamp). Таблицы likes, dislikes, unlikes, undislikes
SELECT 'likes' AS tbl, count() AS total, uniqExact(uid, item_id, timestamp) AS uniq_key, total - uniq_key AS dup_rows FROM yambda_bronze.likes
UNION ALL
SELECT 'dislikes', count(), uniqExact(uid, item_id, timestamp), count() - uniqExact(uid, item_id, timestamp) FROM yambda_bronze.dislikes
UNION ALL
SELECT 'unlikes', count(), uniqExact(uid, item_id, timestamp), count() - uniqExact(uid, item_id, timestamp) FROM yambda_bronze.unlikes
UNION ALL
SELECT 'undislikes', count(), uniqExact(uid, item_id, timestamp), count() - uniqExact(uid, item_id, timestamp) FROM yambda_bronze.undislikes;

# Проверка на дубликаты по 4 атрибутам (uid, item_id, timestamp, is_organic). Таблицы likes, dislikes, unlikes, undislikes
SELECT 'likes' AS tbl_1, count() AS total, uniqExact(uid, item_id, timestamp, is_organic) AS uniq_key, total - uniq_key AS dup_rows FROM yambda_bronze.likes
UNION ALL
SELECT 'dislikes', count(), uniqExact(uid, item_id, timestamp, is_organic), count() - uniqExact(uid, item_id, timestamp) FROM yambda_bronze.dislikes
UNION ALL
SELECT 'unlikes', count(), uniqExact(uid, item_id, timestamp, is_organic), count() - uniqExact(uid, item_id, timestamp) FROM yambda_bronze.unlikes
UNION ALL
SELECT 'undislikes', count(), uniqExact(uid, item_id, timestamp, is_organic), count() - uniqExact(uid, item_id, timestamp) FROM yambda_bronze.undislikes;


# проверка на дубликаты по 3 атрибутам. Таблица listens
SELECT count() AS dup_groups, sum(c) - count() AS extra_rows
FROM (
    SELECT uid, item_id, timestamp, count() AS c
    FROM yambda_bronze.listens
    GROUP BY uid, item_id, timestamp
    HAVING c > 1
)
SETTINGS max_bytes_before_external_group_by = 3000000000;

# проверка на дубликаты по 6 атрибутам. Таблица listens
SELECT count() AS dup_groups, sum(c) - count() AS extra_rows
FROM (
    SELECT uid, item_id, timestamp, is_organic, played_ratio_pct, track_length_seconds, count() AS c
    FROM yambda_bronze.listens
    GROUP BY uid, item_id, timestamp, is_organic, played_ratio_pct, track_length_seconds
    HAVING c > 1
)
SETTINGS max_bytes_before_external_group_by = 3000000000;


# Ниже идут проверки на NULL во всех таблицах, проверяем на NULL т.к. в свойствах атрибутах имеется свойсвто Nullable()
DESCRIBE TABLE file('yambda/flat/500m/listens.parquet', Parquet);

SELECT count() AS total,
       countIf(uid IS NULL) AS null_uid,
       countIf(item_id IS NULL) AS null_item,
       countIf(timestamp IS NULL) AS null_ts,
       countIf(is_organic IS NULL) AS null_org,
       countIf(played_ratio_pct IS NULL) AS null_ratio,
       countIf(track_length_seconds IS NULL) AS null_len
FROM file('yambda/flat/500m/listens.parquet', Parquet);


DESCRIBE TABLE file('yambda/flat/500m/likes.parquet', Parquet);

SELECT count() AS total,
       countIf(uid IS NULL) AS null_uid,
       countIf(item_id IS NULL) AS null_item,
       countIf(timestamp IS NULL) AS null_ts,
       countIf(is_organic IS NULL) AS null_org
FROM file('yambda/flat/500m/likes.parquet', Parquet);

DESCRIBE TABLE file('yambda/flat/500m/dislikes.parquet', Parquet);

SELECT count() AS total,
       countIf(uid IS NULL) AS null_uid,
       countIf(item_id IS NULL) AS null_item,
       countIf(timestamp IS NULL) AS null_ts,
       countIf(is_organic IS NULL) AS null_org
FROM file('yambda/flat/500m/dislikes.parquet', Parquet);

DESCRIBE TABLE file('yambda/flat/500m/unlikes.parquet', Parquet);

SELECT count() AS total,
       countIf(uid IS NULL) AS null_uid,
       countIf(item_id IS NULL) AS null_item,
       countIf(timestamp IS NULL) AS null_ts,
       countIf(is_organic IS NULL) AS null_org
FROM file('yambda/flat/500m/unlikes.parquet', Parquet);

DESCRIBE TABLE file('yambda/flat/500m/undislikes.parquet', Parquet);

SELECT count() AS total,
       countIf(uid IS NULL) AS null_uid,
       countIf(item_id IS NULL) AS null_item,
       countIf(timestamp IS NULL) AS null_ts,
       countIf(is_organic IS NULL) AS null_org
FROM file('yambda/flat/500m/undislikes.parquet', Parquet);

SELECT count() AS total,
       countIf(track_length_seconds = 0) AS zero_len,
       countIf(played_ratio_pct = 0) AS zero_ratio,
       countIf(played_ratio_pct > 100) AS over_100
FROM yambda_silver.listens;

SELECT count() FROM yambda_silver.listens;

SELECT min(timestamp), max(timestamp),
       max(timestamp) / 86400 AS days_span,
       countIf(timestamp % 5 != 0) AS not_multiple_of_5
FROM yambda_silver.likes;

SELECT count() AS items_with_varying_length
FROM (
    SELECT item_id FROM yambda_silver.listens
    GROUP BY item_id
    HAVING min(track_length_seconds) != max(track_length_seconds)
);

# Проверка на кол-во треков в каждой категории длительности
SELECT
    multiIf(track_length_seconds < 120, '1: до 2 мин',
            track_length_seconds < 180, '2: 2-3 мин',
            track_length_seconds < 240, '3: 3-4 мин',
            track_length_seconds < 300, '4: 4-5 мин',
            track_length_seconds < 420, '5: 5-7 мин', '6: больше 7 мин') AS len_bucket,
    uniqExact(item_id) AS tracks,
    count() AS listens,
    count() / uniqExact(item_id) AS listens_per_track,
    countIf(played_ratio_pct >= 50) / count() AS listen_plus_rate,
    avg(least(played_ratio_pct, 100)) AS avg_played_pct
FROM yambda_silver.listens
GROUP BY len_bucket
ORDER BY len_bucket;