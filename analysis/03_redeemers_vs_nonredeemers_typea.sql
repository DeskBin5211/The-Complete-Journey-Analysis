WITH redeemers AS (
    SELECT DISTINCT campaign, household_key
    FROM analytics.coupon_redempt
),
grouped AS (
    SELECT s.campaign,
           r.household_key IS NOT NULL AS redeemed,
           s.before_weekly,
           s.during_weekly - s.before_weekly AS change
    FROM analytics.campaign_household_spend s
    LEFT JOIN redeemers r
           ON r.campaign = s.campaign
          AND r.household_key = s.household_key
    WHERE s.targeted
),
summary AS (
    SELECT campaign,
           COUNT(*) FILTER (WHERE redeemed) AS redeemers,
           COUNT(*) FILTER (WHERE NOT redeemed) AS non_redeemers,
           AVG(before_weekly) FILTER (WHERE redeemed) AS redeemer_before,
           AVG(before_weekly) FILTER (WHERE NOT redeemed) AS non_redeemer_before,
           AVG(change) FILTER (WHERE redeemed) AS redeemer_change,
           AVG(change) FILTER (WHERE NOT redeemed) AS non_redeemer_change
    FROM grouped
    GROUP BY campaign
)
SELECT campaign,
       redeemers,
       non_redeemers,
       ROUND(redeemer_before, 2) AS redeemer_before,
       ROUND(non_redeemer_before, 2) AS non_redeemer_before,
       ROUND(redeemer_change, 2) AS redeemer_change,
       ROUND(non_redeemer_change, 2) AS non_redeemer_change,
       ROUND(redeemer_change - non_redeemer_change, 2) AS difference
FROM summary WHERE campaign IN (30, 8, 26, 13, 18)
ORDER BY difference DESC NULLS LAST;