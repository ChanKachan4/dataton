CREATE TABLE yambda_gold.pd_item_length
ENGINE = MergeTree ORDER BY item_id AS
SELECT
    item_id,
    min(track_length_seconds) AS len_sec,
    count() AS listens,
    uniq(uid) AS listeners,
    countIf(played_ratio_pct >= 50) AS listens_50,
    uniqIf(uid, played_ratio_pct >= 50) AS listeners_50,
    countIf(is_organic) AS listens_organic,
    countIf(is_organic AND played_ratio_pct >= 50) AS listens_50_organic,
    countIf(toUInt64(played_ratio_pct) * track_length_seconds / 100 >= 30) AS listens_30s,
    sum(least(played_ratio_pct, 100)) AS sum_played_pct
FROM yambda_silver.listens
GROUP BY item_id
SETTINGS max_bytes_before_external_group_by = 2000000000;

CREATE TABLE yambda_gold.pd_user_length
ENGINE = MergeTree ORDER BY (uid, len_min, is_organic) AS
SELECT
    uid,
    least(intDiv(track_length_seconds, 60), 15) AS len_min,
    is_organic,
    count() AS listens,
    countIf(played_ratio_pct >= 50) AS listens_50,
    countIf(toUInt64(played_ratio_pct) * track_length_seconds / 100 >= 30) AS listens_30s,
    sum(least(played_ratio_pct, 100)) AS sum_played_pct
FROM yambda_silver.listens
GROUP BY uid, len_min, is_organic
SETTINGS max_bytes_before_external_group_by = 2000000000;