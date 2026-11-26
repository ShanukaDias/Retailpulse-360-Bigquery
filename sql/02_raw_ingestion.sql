CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_raw.orders` AS
SELECT * FROM `bigquery-public-data.thelook_ecommerce.orders`;

CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_raw.order_items` AS
SELECT * FROM `bigquery-public-data.thelook_ecommerce.order_items`;

CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_raw.users` AS
SELECT * FROM `bigquery-public-data.thelook_ecommerce.users`;

CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_raw.products` AS
SELECT * FROM `bigquery-public-data.thelook_ecommerce.products`;

CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_raw.distribution_centers` AS
SELECT * FROM `bigquery-public-data.thelook_ecommerce.distribution_centers`;

CREATE OR REPLACE TABLE `gen-lang-client-0796201923.retailpulse_raw.events` AS
SELECT * FROM `bigquery-public-data.thelook_ecommerce.events`;