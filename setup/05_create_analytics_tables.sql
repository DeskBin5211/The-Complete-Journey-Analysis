CREATE TABLE analytics.transaction_data AS
SELECT 
	household_key::INTEGER AS household_key,
	basket_id::BIGINT AS basket_id,
	day::INTEGER AS day,
	product_id::INTEGER AS product_id,
    quantity::INTEGER AS quantity,
    sales_value::NUMERIC(10,2) AS sales_value,
    store_id::INTEGER AS store_id,
    retail_disc::NUMERIC(10,2) AS retail_disc,
    trans_time::INTEGER AS trans_time,
    week_no::INTEGER AS week_no,
    coupon_disc::NUMERIC(10,2) AS coupon_disc,
    coupon_match_disc::NUMERIC(10,2) AS coupon_match_disc
FROM raw.transaction_data;

CREATE TABLE analytics.transaction_data_above_zero AS
SELECT * FROM analytics.transaction_data WHERE quantity > 0 OR sales_value > 0;

CREATE TABLE analytics.campaign_desc AS
SELECT
    description::TEXT AS description,
    campaign_id::INTEGER AS campaign,
    start_day::INTEGER AS start_day,
    end_day::INTEGER AS end_day
FROM raw.campaign_desc;

CREATE TABLE analytics.campaign_table AS
SELECT
    description::TEXT AS description,
    household_key::INTEGER AS household_key,
    campaign::INTEGER AS campaign
FROM raw.campaign_table;

CREATE TABLE analytics.coupon AS
SELECT
	coupon_upc::BIGINT AS coupon_upc,
	product_id::INTEGER AS product_id,
	campaign::INTEGER AS campaign
FROM raw.coupon;

CREATE TABLE analytics.coupon_redempt AS
SELECT
	household_key::INTEGER AS household_key,
	day::INTEGER AS day,
	coupon_upc::BIGINT AS coupon_upc,
	campaign::INTEGER AS campaign
FROM raw.coupon_redempt;

CREATE TABLE analytics.hh_demographic AS
SELECT
	age_desc::TEXT AS age_desc,
	marital_status::TEXT AS marital_status_code,
	income_desc::TEXT AS income_desc,
	homeowner_desc::TEXT AS homeowner_desc,
	hh_comp_desc::TEXT AS hh_comp_desc,
	household_size_desc::TEXT AS household_size_desc,
	kid_category_desc::TEXT AS kid_category_desc,
	household_key::INTEGER AS household_key
FROM raw.hh_demographic;

CREATE TABLE analytics.product AS
SELECT
    product_id::INTEGER AS product_id,
    manufacturer_id::INTEGER AS manufacturer_id,
    department::TEXT AS department,
    brand::TEXT AS brand,
    commodity_description::TEXT AS commodity_description,
    sub_commodity_description::TEXT AS sub_commodity_description,
    curr_size_of_product::TEXT AS curr_size_of_product
FROM raw.product;

CREATE TABLE analytics.redemptions AS
SELECT t1.campaign, t1.households_redeemed, t2.households_targeted, (t1.households_redeemed::NUMERIC / t2.households_targeted::NUMERIC * 100)::NUMERIC(10,2) AS redemption_score
FROM
(SELECT campaign, COUNT(DISTINCT household_key) AS households_redeemed FROM analytics.coupon_redempt
GROUP BY campaign) t1
JOIN
(SELECT campaign, COUNT(DISTINCT household_key) AS households_targeted FROM analytics.campaign_table
GROUP BY campaign) t2
ON t1.campaign = t2.campaign;