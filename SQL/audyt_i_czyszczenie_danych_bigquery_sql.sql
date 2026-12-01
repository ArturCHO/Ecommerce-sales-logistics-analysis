-- ============================================================================
-- ETAP 1: AUDYT JAKOŚCI DANYCH (DATA QUALITY CHECK)
-- Baza: Google BigQuery | Dataset: olist_raw
-- ============================================================================

-- 1. Sprawdzenie liczby wierszy w kluczowych tabelach
-- UNION ALL: łączy wyniki kilku zapytań pionowo (jeden pod drugim) bez usuwania duplikatów.
-- AS table_name / AS row_count: aliasy nadajemy tylko w pierwszym SELECT, bo to z niego SQL bierze nazwy kolumn.
SELECT 'Orders' AS table_name, COUNT(*) AS row_count FROM `olist_raw.Orders`
UNION ALL
SELECT 'Order_Items', COUNT(*) FROM `olist_raw.Order_Items`
UNION ALL
SELECT 'Order_Reviews', COUNT(*) FROM `olist_raw.Order_Reviews`
UNION ALL
SELECT 'Products', COUNT(*) FROM `olist_raw.Products`
UNION ALL
SELECT 'Translation', COUNT(*) FROM `olist_raw.Translation`
UNION ALL
SELECT 'Customers', COUNT(*) FROM `olist_raw.Customers`
UNION ALL
SELECT 'Order_Payments', COUNT(*) FROM `olist_raw.Order_Payments`;


-- 2. Sprawdzenie duplikatów klucza głównego w tabeli Orders
-- COUNT(DISTINCT ...): zlicza wyłącznie unikalne wartości. Jeśli wynik = COUNT(*), nie ma duplikatów.
SELECT 
  COUNT(*) AS total_rows,
  COUNT(DISTINCT order_id) AS unique_orders
FROM `olist_raw.Orders`;


-- 3. Audyt statusów zamówień oraz brakujących dat dostawy (NULL)
-- COUNTIF(warunek): funkcja specyficzna dla BigQuery, zlicza tylko wiersze spełniające dany warunek.
SELECT 
  order_status,
  COUNT(*) AS orders_count,
  COUNTIF(order_delivered_customer_date IS NULL) AS missing_delivery_date
FROM `olist_raw.Orders`
GROUP BY order_status
ORDER BY orders_count DESC;


-- 4. Audyt kategorii produktów i tłumaczeń (POPRAWIONE pod błąd nagłówków w Translation)
-- Ponieważ BigQuery nazwało kolumny w Translation jako string_field_0 i string_field_1,
-- używamy podzapytania (subquery) w LEFT JOIN, aby odfiltrować wiersz z nagłówkiem i nadać poprawne nazwy.
SELECT 
  COUNT(*) AS total_products,
  COUNTIF(p.product_category_name IS NULL) AS missing_category,
  COUNTIF(p.product_category_name IS NOT NULL AND t.category_en IS NULL) AS missing_translation
FROM `olist_raw.Products` p
LEFT JOIN (
  SELECT 
    string_field_0 AS category_pt,
    string_field_1 AS category_en
  FROM `olist_raw.Translation`
  WHERE string_field_0 != 'product_category_name' -- pomijamy wiersz nagłówkowy wczytany jako dane
) t
  ON p.product_category_name = t.category_pt;
