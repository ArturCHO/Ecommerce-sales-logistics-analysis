# Analiza sprzedaży, logistyki i satysfakcji klientów w E-Commerce (Olist)

## 1. Cel biznesowy projektu
Projekt polega na kompleksowej analizie danych sprzedażowych i logistycznych brazylijskiej platformy e-commerce **Olist** (ok. 100 tys. zamówień z lat 2016–2018). 

Główne pytania biznesowe, na które odpowiada analiza:
1. Jak opóźnienia w dostawach wpływają na oceny wystawiane przez klientów (1–5 gwiazdek)?
2. Które kategorie produktów generują największy przychód, a które najwyższy odsetek anulowań?
3. Jak wygląda retencja klientów oraz jakie metody płatności dominują na platformie?

## 2. Wykorzystane technologie
* **Baza danych / Chmura:** Google BigQuery (SQL)
* **Wizualizacja (w przygotowaniu):** Power BI / Looker Studio
* **Kontrola wersji:** GitHub

## 3. Etap 1: Audyt danych i wyzwania jakościowe (Data Quality)

Przed przystąpieniem do właściwej analizy przeprowadzono audyt 7 kluczowych tabel (`Orders`, `Order_Items`, `Order_Reviews`, `Products`, `Translation`, `Customers`, `Order_Payments`). Skrypt znajduje się w pliku `audyt_i_czyszczenie_danych_bigquery_sql.sql`.

**Kluczowe odkrycia i rozwiązane problemy:**
* **Integralność klucza głównego:** Tabela `Orders` zawiera 99 441 wierszy i dokładnie 99 441 unikalnych `order_id` — brak duplikatów zamówień.
* **Anomalie w statusach i datach dostawy:**
  * Spośród 96 478 zamówień o statusie `delivered`, 8 zamówień nie posiada daty dostawy (`NULL`) — zostaną one odfiltrowane w analizie czasu dostaw.
  * Spośród 625 zamówień o statusie `canceled`, 6 posiada uzupełnioną datę dostawy (prawdopodobne zwroty po dostarczeniu lub błędy statusowania w systemie).
* **Braki w kategoriach produktów:** W tabeli `Products` (32 951 produktów) zidentyfikowano 610 produktów bez kategorii (`NULL`) oraz 13 bez angielskiego tłumaczenia — w analizie zostaną obsłużone funkcją `COALESCE`.
* **Problem podczas ładowania danych (Schema Auto-detect w BigQuery):**
  * *Problem:* Podczas importu tabeli słownikowej `Translation` mechanizm Auto-detect nie rozpoznał wiersza nagłówkowego (tabela miała 72 wiersze zamiast 71, a kolumny otrzymały domyślne nazwy `string_field_0` i `string_field_1`).
  * *Rozwiązanie:* Zastosowano filtrowanie wiersza nagłówkowego (`WHERE string_field_0 != 'product_category_name'`) oraz aliasowanie kolumn na poziomie zapytania SQL / widoku czyszczącego.

### Kluczowe odkrycia i rozwiązane problemy:
* **Integralność klucza głównego:** Tabela `Orders` zawiera `99 441` wierszy i dokładnie `99 441` unikalnych `order_id` — brak duplikatów zamówień.
* **Anomalie w statusach i datach dostawy:**
  * Spośród `96 478` zamówień o statusie `delivered`, **8 zamówień nie posiada daty dostawy (`NULL`)** — zostaną one odfiltrowane w analizie czasu dostaw.
  * Spośród `625` zamówień o statusie `canceled`, **6 posiada uzupełnioną datę dostawy** (prawdopodobne zwroty po dostarczeniu lub błędy statusowania w systemie).
* **Problem podczas ładowania danych (Schema Auto-detect w BigQuery):**
  * *Problem:* Podczas importu tabeli słownikowej `Translation` mechanizm Auto-detect nie rozpoznał wiersza nagłówkowego (tabela miała 72 wiersze zamiast 71, a kolumny otrzymały domyślne nazwy `string_field_0` i `string_field_1`).
  * *Rozwiązanie:* Zastosowano filtrowanie wiersza nagłówkowego (`WHERE string_field_0 != 'product_category_name'`) oraz aliasowanie kolumn na poziomie zapytania SQL / widoku czyszczącego.

---
*Projekt w trakcie realizacji — kolejne sekcje (analiza eksploracyjna, dashboard, rekomendacje biznesowe) zostaną dodane w kolejnych etapach.*
