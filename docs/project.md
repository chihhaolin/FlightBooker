# Project: Flight Booker (Ruby on Rails)

來源：The Odin Project — Full Stack Ruby on Rails Path
URL: https://www.theodinproject.com/lessons/ruby-on-rails-flight-booker

## 專案簡介
本專案的目的是練習比較進階的 Rails 表單處理（下拉選單、radio buttons、nested submissions），實作一個典型「單程機票」預訂流程的前三步：

1. 輸入出發/抵達機場與日期 → 點擊「Search」
2. 從可用航班清單中選擇一個
3. 為每位乘客填寫旅客資訊
4. 填寫付款資訊（**本專案不實作**，正式專案才會用 PayPal / Stripe 等 API）

## 學習重點
- 下拉選單（含日期 select）的建立與 prepopulate
- Radio buttons 的使用
- Nested attributes 與多筆子物件的 form submission
- 用 GET 將搜尋條件透過 query params 帶入 controller
- Model associations（多對多、has_many through 概念）
- 用 `db/seeds.rb` 與 `rake db:seed:replant` 快速重建測試資料

---

## Setup

- 建立新的 Rails app（例如 `odin-flight-booker`）和新的 Git repo
- 修改 `README` 描述專案內容並回連到原始題目
- 思考所需的資料架構（models、associations、欄位）
- 用 `db/seeds.rb` 寫入測試資料
- 開發過程可使用 `rake db:seed:replant` 一次清空並重新灌入 seed（**僅限玩具專案，不要在 production 用**）

---

## Screen 1：Search（搜尋航班）

### Models
- **Airport**
  - 至少要有機場代碼（例如 `"SFO"`、`"NYC"`）
- **Flight**
  - 出發機場 id（departure_airport_id）
  - 抵達機場 id（arrival_airport_id）
  - 出發時間（start datetime）
  - 飛行時長（flight duration）

### Associations 需求
- `Flight.first.departure_airport` → 回傳 Airport
- `Flight.first.arrival_airport` → 回傳 Airport
- `Airport.first.departing_flights` → 回傳該機場出發的 Flight 清單
- `Airport.first.arriving_flights` → 回傳抵達該機場的 Flight 清單

### Seeds
- 建立數個 Airports
- 建立多筆 Flights（涵蓋不同日期、不同機場組合）

### Routes / Controller
- `FlightsController`
- `/flights` 為 root route（index 同時負責搜尋與顯示結果）
- 搜尋與結果顯示在「同一個頁面」

### Search Form（位於 `/flights` index）
- 使用 **GET**（不是 POST）送回同一個 URL
- 四個下拉選單：
  1. 出發機場（所有 airports）
  2. 抵達機場（所有 airports）
  3. 乘客人數（1–4）
  4. 日期（**只列出有實際 flight 存在的日期**）
- 機場下拉不需要做動態限制（正式情境會用 JavaScript），允許使用者隨意選擇

### 參考資源
- Stack Overflow：在 dropdown 中格式化日期
- Stack Overflow：選擇月份/年份
- Rails `DateHelper` API Docs

---

## Screen 2：Pick a Flight（選擇航班）

### 行為
- 使用者送出搜尋表單後，URL 會帶 query params，例如：
```
  /flights?departure_code=SFO&arrival_code=NYC&date=20131215&num_tickets=2
```
- Controller 偵測到這些參數時，透過 model 的查詢方法找出符合條件的 flights
- 將結果回傳給 `app/views/flights/index.html.erb`
- **不要移除上方的搜尋表單**：使用者要能再次搜尋

### 結果列表
- 結果區用「另一個 form」包起來（與搜尋表單分開）
- 每一筆 flight 旁邊放一個 **radio button**
- 使用者選一筆 flight 後送出
- Form 送到 `BookingsController#new`，使用 **GET** 方法
- 必須包含一個 hidden field，帶上乘客人數（num_tickets）

---

## Screen 3：Passenger Information（乘客資訊）

### Models
- **Booking**
  - 與 Flight 關聯
  - 與多個 Passengers 關聯
- **Passenger**
  - `name`
  - `email`
  - 與 Booking 關聯
- 不需要另外建立 `Ticket` model（假設後端航空公司會處理）

### Associations
- Booking ↔ Flight
- Booking ↔ Passenger（has_many）
- Flight ↔ Passenger（可透過 Booking）

### Routes / Controller
- 建立 `BookingsController` 與對應 routes

### `#new` Action
- 接收 flight ID 與 passenger 數量參數
- 在 controller 裡為每位乘客 `build` 一個空白的 `Passenger` 物件
- View 中使用 **`fields_for`** 建立 nested sub-forms
- 顯示：當前選定的日期、出發/抵達機場、Flight ID、與每位乘客的輸入欄位（name、email）

### `#create` Action
- 建立新的 Booking（連到對應的 Flight）
- 同時接收 nested attributes，為每位乘客建立 Passenger 物件
- 注意 **strong parameters** 要允許 nested 屬性
- 在 Booking model 裡實作 `accepts_nested_attributes_for :passengers`

### 完成後
- 成功送出 → 導到 booking 的 `#show` 頁面
- Show 頁面顯示完整的訂位資訊（flight + 所有乘客資料）
- 確認整個訂票流程能順利從頭跑到尾

### 參考資源
- Rails API：`accepts_nested_attributes_for`
- Stack Overflow：nested attributes 與 mass assignment 的處理

---

## 驗收 Checklist
- [ ] Airport / Flight / Booking / Passenger models 與 associations 正確
- [ ] `db/seeds.rb` 可重建出可搜尋的航班資料
- [ ] `/flights` 顯示搜尋表單（4 個下拉選單，日期僅顯示有航班的日期）
- [ ] 搜尋使用 GET，URL 帶 query params
- [ ] 搜尋結果顯示於同一頁，每筆航班可用 radio 選擇
- [ ] 選擇 flight 後帶 hidden 的乘客數送到 `BookingsController#new`
- [ ] `#new` 用 `fields_for` 為每位乘客生成 sub-form
- [ ] `#create` 透過 `accepts_nested_attributes_for` 一次建立 Booking + 多位 Passenger
- [ ] Strong parameters 正確允許 nested attributes
- [ ] 成功後導向 Booking 的 `#show` 顯示完整訂位資訊

---

## 想跟 Claude Code 討論的問題（可自行調整）
1. 資料架構（schema/migrations）建議怎麼設計？
2. 日期下拉只顯示「有航班的日期」最乾淨的實作方式？
3. 搜尋查詢要寫在 controller 還是抽到 model scope/class method？
4. `accepts_nested_attributes_for` 在 Rails 新版本（含 Hotwire/Turbo）的最佳實踐？
5. 測試該怎麼寫（model spec、request spec、system spec）？
6. UI/CSS 要不要加入 Tailwind 或 Bootstrap？