WITH redeemed AS (
    SELECT DISTINCT campaign, household_key
    FROM analytics.coupon_redempt
),
targeted AS (
    SELECT t.household_key, t.campaign, c.start_day, c.end_day,
           c.description,
           r.household_key IS NOT NULL AS redeemed
    FROM analytics.campaign_table t
    JOIN analytics.campaign_desc c ON c.campaign = t.campaign
    LEFT JOIN redeemed r
           ON r.household_key = t.household_key
          AND r.campaign = t.campaign
),
history AS (
    SELECT cur.campaign, cur.household_key, cur.redeemed,
           COUNT(past.campaign) AS past_campaigns,
           COUNT(*) FILTER (WHERE past.redeemed) AS past_redeemed
    FROM targeted cur
    LEFT JOIN targeted past
           ON past.household_key = cur.household_key
          AND past.end_day < cur.start_day
    WHERE cur.description = 'TypeA'
    GROUP BY cur.campaign, cur.household_key, cur.redeemed
)
SELECT campaign,
       redeemed,
       COUNT(*) AS households,
       COUNT(*) FILTER (WHERE past_campaigns > 0) AS households_with_history,
       ROUND(100.0 * SUM(past_redeemed)
           / NULLIF(SUM(past_campaigns), 0), 1) AS past_redemption_rate_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE past_redeemed > 0)
           / NULLIF(COUNT(*) FILTER (WHERE past_campaigns > 0), 0), 1)
           AS pct_ever_redeemed_before
FROM history
GROUP BY campaign, redeemed
ORDER BY campaign, redeemed DESC;