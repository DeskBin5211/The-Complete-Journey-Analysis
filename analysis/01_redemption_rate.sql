SELECT t1.campaign, t1.households_redeemed, t2.households_targeted, (t1.households_redeemed::NUMERIC / t2.households_targeted::NUMERIC * 100)::NUMERIC(10,2) AS redemption_score
FROM
(SELECT campaign, COUNT(DISTINCT household_key) AS households_redeemed FROM analytics.coupon_redempt
GROUP BY campaign) t1
JOIN
(SELECT campaign, COUNT(DISTINCT household_key) AS households_targeted FROM analytics.campaign_table
GROUP BY campaign) t2
ON t1.campaign = t2.campaign;