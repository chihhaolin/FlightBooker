# Flight Booker 進度追蹤

題目來源：`docs/project.md`

完成一個 tier 就把該行的 `[ ]` 改成 `[x]`。

---

## Tier 1 — 資料層
打好底，4 個 model + associations 都跑得通。

- [x] Airport / Flight / Booking / Passenger 四個 model 與 migration
- [x] `Flight#departure_airport`、`Flight#arrival_airport`
- [x] `Airport#departing_flights`、`Airport#arriving_flights`
- [x] `Booking has_many :passengers`、`Booking belongs_to :flight`

## Tier 2 — Seed 資料
有資料才測得了搜尋。

- [x] `db/seeds.rb` 建立 ≥ 4 個機場、≥ 20 筆航班、涵蓋 ≥ 3 個不同日期
- [x] `bin/rails db:seed:replant` 跑得過

## Tier 3 — 首頁與搜尋表單（Screen 1）
打開 `/` 看得到搜尋介面。

- [x] `root` 設為 `flights#index`
- [x] 4 個下拉：出發機場、抵達機場、乘客數 (1–4)、日期
- [x] 日期下拉**只列出有航班的日期**
- [x] 表單用 GET 送回同一個 URL

## Tier 4 — 搜尋結果（Screen 2）
帶 query 進來看得到結果，可以選一筆繼續。

- [x] Controller 依 query params 找出符合的 flights
- [x] 結果顯示在同一頁，搜尋表單仍在
- [x] 每筆 flight 一個 radio button
- [x] 送出時用 GET 到 `BookingsController#new`，帶 hidden `num_tickets`

## Tier 5 — 訂位表單（Screen 3a）
依 num_tickets 動態長出對應數量的乘客欄位。

- [x] `BookingsController#new` 用 `build` 建空白 Passenger
- [x] View 用 `fields_for` 為每位乘客產生 sub-form
- [x] 顯示航班資訊 + N 組 (name, email)

## Tier 6 — 送出訂位（Screen 3b）
資料一次落 DB：1 個 Booking + N 個 Passenger。

- [x] Booking model 加 `accepts_nested_attributes_for :passengers`
- [x] Strong parameters 允許 `passengers_attributes`
- [x] 成功 → redirect 到 `#show`；失敗 → render `:new`

## Tier 7 — 確認頁與端到端
看得到完整訂位、整條流程跑得通。

- [x] `Booking#show` 顯示航班 + 所有乘客
- [x] 從 `/` 一路訂到看見 show 頁面（system test：`test/system/booking_flow_test.rb`）
- [x] `bin/rubocop` 與 `bin/rails test` 都過

---

## 依賴關係
```
Tier 1 → Tier 2 → Tier 3 → Tier 4 → Tier 5 → Tier 6 → Tier 7
```
順著做就不會卡。每完成一個 tier 建議 commit 一次。
