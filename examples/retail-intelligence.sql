-- AI-ready retail reference: fully synthetic DuckDB demonstration.
-- Monetary values are AUD; returns reverse both revenue and associated cost.
CREATE OR REPLACE TABLE orders AS
SELECT * FROM (VALUES
 (1,'Online', DATE '2026-01-01',100.00::DECIMAL(12,2),40.00::DECIMAL(12,2)),
 (2,'Store', DATE '2026-01-01',80.00::DECIMAL(12,2),32.00::DECIMAL(12,2)),
 (3,'Online', DATE '2026-01-02',50.00::DECIMAL(12,2),20.00::DECIMAL(12,2))
) AS t(order_id, channel, order_date, gross_sales, gross_cost);
CREATE OR REPLACE TABLE returns AS
SELECT * FROM (VALUES (3,20.00::DECIMAL(12,2),8.00::DECIMAL(12,2)))
AS t(order_id, refund, returned_cost);
CREATE OR REPLACE VIEW order_metrics AS
WITH refunds AS (
 SELECT order_id, SUM(refund) AS refunds, SUM(returned_cost) AS returned_cost
 FROM returns GROUP BY order_id
)
SELECT o.order_id, o.channel, o.order_date, o.gross_sales,
 COALESCE(r.refunds,0) AS refunds,
 o.gross_sales-COALESCE(r.refunds,0) AS net_revenue,
 o.gross_cost-COALESCE(r.returned_cost,0) AS net_cost
FROM orders o LEFT JOIN refunds r USING(order_id);
CREATE OR REPLACE VIEW channel_metrics AS
SELECT channel, SUM(gross_sales) AS gross_sales, SUM(refunds) AS refunds,
 SUM(net_revenue) AS net_revenue, SUM(net_cost) AS net_cost,
 SUM(net_revenue-net_cost) AS gross_profit,
 ROUND(100*SUM(net_revenue-net_cost)/NULLIF(SUM(net_revenue),0),2) AS gross_margin_pct
FROM order_metrics GROUP BY channel;
SELECT * FROM channel_metrics ORDER BY channel;
