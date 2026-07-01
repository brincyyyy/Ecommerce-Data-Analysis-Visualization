SELECT * FROM sales LIMIT 20;

-- Column Information (data types + non-null counts)
SELECT 
    COUNT(*) as total_rows,
    COUNT(DISTINCT InvoiceNo) as unique_invoices,
    COUNT(DISTINCT StockCode) as unique_products,
    COUNT(DISTINCT CustomerID) as unique_customers,
    COUNT(DISTINCT Country) as unique_countries
FROM sales;



-- Missing Values Check
SELECT 
    COUNT(CASE WHEN CustomerID IS NULL THEN 1 END) as missing_customerid,
    COUNT(CASE WHEN Description IS NULL THEN 1 END) as missing_description,
    COUNT(CASE WHEN UnitPrice IS NULL OR UnitPrice <= 0 THEN 1 END) as invalid_price,
    ROUND(100.0 * COUNT(CASE WHEN CustomerID IS NULL THEN 1 END) / COUNT(*), 2) as pct_missing_customer
FROM sales;




-- Quantity & Price Statistics
SELECT 
    MIN(Quantity) as min_quantity,
    MAX(Quantity) as max_quantity,
    AVG(Quantity) as avg_quantity,
    MIN(UnitPrice) as min_price,
    MAX(UnitPrice) as max_price,
    AVG(UnitPrice) as avg_price,
    SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) as negative_quantities
FROM sales;




-- Distribution by Country (Top 10)
SELECT 
    Country,
    COUNT(*) as transaction_count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM sales), 2) as percentage
FROM sales 
GROUP BY Country 
ORDER BY transaction_count DESC 
LIMIT 10;





-- Transactions Over Time (Daily)
SELECT 
    DATE(InvoiceDate) as transaction_date,
    COUNT(*) as daily_transactions,
    SUM(Quantity * UnitPrice) as daily_revenue
FROM sales 
GROUP BY DATE(InvoiceDate) 
ORDER BY transaction_date 
LIMIT 30;






-- Most Common Products
SELECT 
    StockCode,
    Description,
    COUNT(*) as frequency
FROM sales 
WHERE Description IS NOT NULL
GROUP BY StockCode, Description 
ORDER BY frequency DESC 
LIMIT 15;





-- Invoice Types (Normal vs Cancelled)
SELECT 
    CASE 
        WHEN InvoiceNo LIKE 'C%' THEN 'Cancelled' 
        ELSE 'Normal' 
    END as invoice_type,
    COUNT(*) as count,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM sales), 2) as percentage
FROM sales 
GROUP BY invoice_type;






-- Average Order Value
SELECT 
    AVG(order_value) as avg_order_value,
    MIN(order_value) as min_order,
    MAX(order_value) as max_order
FROM (
    SELECT InvoiceNo, SUM(Quantity * UnitPrice) as order_value
    FROM sales 
    GROUP BY InvoiceNo
) sub;







-- High Value Customers (Top 10 by Revenue)
SELECT 
    CustomerID,
    Country,
    COUNT(DISTINCT InvoiceNo) as num_orders,
    SUM(Quantity * UnitPrice) as total_spent
FROM sales 
WHERE CustomerID IS NOT NULL
GROUP BY CustomerID, Country
ORDER BY total_spent DESC 
LIMIT 10;






-- Top Countries by Revenue
SELECT 
    Country,
    COUNT(*) as transactions,
    SUM(Quantity * UnitPrice) as revenue,
    COUNT(DISTINCT CustomerID) as customers
FROM sales 
GROUP BY Country 
ORDER BY revenue DESC 
LIMIT 10;





-- Top Products
SELECT 
    StockCode,
    Description,
    COUNT(*) as orders,
    SUM(Quantity) as total_units,
    SUM(Quantity * UnitPrice) as revenue
FROM sales 
WHERE Quantity > 0
GROUP BY StockCode, Description 
ORDER BY revenue DESC 
LIMIT 20;





-- Monthly Sales Trend
SELECT 
    strftime('%Y-%m', InvoiceDate) as month,
    COUNT(*) as transactions,
    SUM(Quantity * UnitPrice) as revenue
FROM sales 
WHERE Quantity > 0
GROUP BY month 
ORDER BY month;




-- Customer Metrics (RFM basics)
SELECT 
    CustomerID,
    COUNT(DISTINCT InvoiceNo) as frequency,
    SUM(Quantity * UnitPrice) as monetary,
    MAX(InvoiceDate) as last_purchase
FROM sales 
WHERE Quantity > 0 AND CustomerID IS NOT NULL
GROUP BY CustomerID
ORDER BY monetary DESC 
LIMIT 50;




-- Cancellations Analysis
SELECT 
    COUNT(CASE WHEN InvoiceNo LIKE 'C%' THEN 1 END) as cancellations,
    COUNT(*) as total_invoices,
    ROUND(100.0 * COUNT(CASE WHEN InvoiceNo LIKE 'C%' THEN 1 END) / COUNT(*), 2) as cancel_pct
FROM sales;





-- Average Order Value
SELECT 
    InvoiceNo,
    SUM(Quantity * UnitPrice) as order_value
FROM sales 
GROUP BY InvoiceNo 
HAVING SUM(Quantity * UnitPrice) > 0
ORDER BY order_value DESC 
LIMIT 10;