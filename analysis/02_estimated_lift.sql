-- table with average weekly spending before and during each campaign
CREATE TABLE analytics.campaign_household_spend AS
WITH windows AS (
    SELECT campaign, start_day, end_day,
           end_day - start_day + 1 AS len,
           start_day - (end_day - start_day + 1) AS pre_start
    FROM analytics.campaign_desc
),
valid AS (  
    SELECT w.*
    FROM windows w
    WHERE pre_start >= 1
      AND end_day <= (SELECT MAX(day) FROM analytics.transaction_data)
),
households AS (
    SELECT DISTINCT household_key FROM analytics.transaction_data
),
eligible AS (
    SELECT v.campaign, v.start_day, v.end_day, v.pre_start, v.len,
           h.household_key,
           EXISTS (
               SELECT 1 FROM analytics.campaign_table t
               WHERE t.household_key = h.household_key
                 AND t.campaign = v.campaign
           ) AS targeted
    FROM valid v
    CROSS JOIN households h
),
spend AS (
    SELECT e.campaign, e.household_key, e.targeted,
           COALESCE(SUM(t.sales_value) FILTER (WHERE t.day < e.start_day), 0)
               / (e.len / 7.0) AS before_weekly,
           COALESCE(SUM(t.sales_value) FILTER (WHERE t.day >= e.start_day), 0)
               / (e.len / 7.0) AS during_weekly
    FROM eligible e
    LEFT JOIN analytics.transaction_data t
           ON t.household_key = e.household_key
          AND t.day BETWEEN e.pre_start AND e.end_day
    GROUP BY e.campaign, e.household_key, e.targeted, e.len
)
SELECT * FROM spend;

-- final estimated lift calculation per campaign
WITH changes AS (
    SELECT campaign,
           COUNT(*) FILTER (WHERE targeted) AS targeted_households,
           COUNT(*) FILTER (WHERE NOT targeted) AS non_targeted_households,
           AVG(during_weekly - before_weekly) FILTER (WHERE targeted)
               AS targeted_change,
           AVG(during_weekly - before_weekly) FILTER (WHERE NOT targeted)
               AS non_targeted_change
    FROM analytics.campaign_household_spend
    GROUP BY campaign
)
SELECT campaign,
       targeted_households,
       non_targeted_households,
       ROUND(targeted_change, 2) AS targeted_change,
       ROUND(non_targeted_change, 2) AS non_targeted_change,
       ROUND(targeted_change - non_targeted_change, 2) AS estimated_lift
FROM changes
ORDER BY estimated_lift DESC NULLS LAST;