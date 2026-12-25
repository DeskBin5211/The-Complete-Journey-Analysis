-- psql commands
\copy raw.campaign_desc FROM 'data/campaign_desc.csv' WITH (FORMAT csv, HEADER true)

\copy raw.campaign_table FROM 'data/campaign_table.csv' WITH (FORMAT csv, HEADER true)

\copy raw.product FROM 'data/product.csv' WITH (FORMAT csv, HEADER true)

\copy raw.transaction_data FROM 'data/transaction_data.csv' WITH (FORMAT csv, HEADER true)

\copy raw.coupon FROM 'data/coupon.csv' WITH (FORMAT csv, HEADER true)

\copy raw.coupon_redempt FROM 'data/coupon_redempt.csv' WITH (FORMAT csv, HEADER true)

\copy raw.hh_demographic FROM 'data/hh_demographic.csv' WITH (FORMAT csv, HEADER true)

