-- ============================================================================
-- ETAP 2: ANALIZA EKSPLORACYJNA I ODPOWIEDZI NA PYTANIA BIZNESOWE (EDA)
-- Baza: Google BigQuery | Dataset: olist_raw
-- ============================================================================

-- 1. Wpływ opóźnień w dostawach na oceny wystawiane przez klientów (1-5 gwiazdek)
-- CTE (WITH ... AS): tworzy tymczasową, pomocniczą tabelę istniejącą tylko na czas
-- wykonania tego jednego zapytania. Ułatwia czytanie i dzielenie logiki na kroki.
WITH delivery_delays AS (
  SELECT 
    o.order_id,
    r.review_score,
    -- DATE_DIFF(data_koncowa, data_poczatkowa, DAY): liczy różnicę w dniach.
    -- Wynik <= 0 oznacza dostawę na czas lub przed czasem; > 0 oznacza dni spóźnienia.
    DATE_DIFF(
      DATE(o.order_delivered_customer_date), 
      DATE(o.order_estimated_delivery_date), 
      DAY
    ) AS delay_days
  FROM `olist_raw.Orders` o
  -- INNER JOIN zostawia tylko zamówienia, które otrzymały ocenę od klienta
  INNER JOIN `olist_raw.Order_Reviews` r
    ON o.order_id = r.order_id
  -- Filtrujemy tylko dostarczone zamówienia z uzupełnioną datą dostawy
  -- (odrzucamy 8 anomalii z NULL wykrytych w Etapie 1)
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)

SELECT 
  -- CASE WHEN działa jak funkcja JEŻELI (IF) w Excelu — grupuje opóźnienia w przedziały
  CASE 
    WHEN delay_days <= 0 THEN '1. On time / Early'
    WHEN delay_days BETWEEN 1 AND 3 THEN '2. Delayed 1-3 days'
    WHEN delay_days BETWEEN 4 AND 7 THEN '3. Delayed 4-7 days'
    ELSE '4. Delayed > 7 days'
  END AS delivery_status,
  COUNT(order_id) AS total_orders,
  -- ROUND(..., 2): zaokrągla wynik do 2 miejsc po przecinku
  ROUND(AVG(review_score), 2) AS avg_review_score,
  -- Procent zamówień w danej grupie z najniższą możliwą oceną (1 gwiazdka)
  ROUND(COUNTIF(review_score = 1) * 100.0 / COUNT(order_id), 1) AS pct_one_star
FROM delivery_delays
GROUP BY delivery_status
ORDER BY delivery_status;


-- 2. Top 10 kategorii produktów pod względem przychodu i ich udział w całkowitej sprzedaży
-- [MIEJSCE NA TWOJE ZAPYTANIE Z ZADANIA NR 2]
