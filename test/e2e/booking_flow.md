# E2E Test Flow: Booking Flow

本文件描述 Flight Booker 的端到端驗收流程，**設計給 Playwright MCP 執行**（也可作為手動回歸測試的 runbook）。

> 自動化測試已存在於 `test/system/booking_flow_test.rb`（Capybara + Selenium）。這份 markdown 是**互補的**，主要用途：
>
> 1. **Claude Code 用 Playwright MCP 視覺驗收**（PR review、UI 改版時的快速檢查）
> 2. **手動 QA runbook**（沒有 MCP 時人類也能照表操課）
> 3. **驗收標準的可讀文件**（不必看 Ruby 也能理解 E2E 行為）

## Prerequisites

1. **Dev server running**：在專案根目錄執行 `bin/dev`，等到看見 `Listening on http://127.0.0.1:3000`
2. **DB seeded**：`bin/rails db:seed:replant` 跑過，預期：
   - 4 機場（SFO / NYC / LAX / ORD）
   - 21 航班、跨 5 個日期
   - Base date 是 `Date.current.next_month.beginning_of_month`（範例若今天是 2026-05-06，日期就是 2026-06-01 ~ 2026-06-05）
3. **Playwright MCP attached**：`/mcp` 列表裡看得到 playwright 是 connected
4. **清掉上次的截圖**：`rm -f tmp/e2e-screenshots/*.png`（避免新舊截圖混在一起，看圖時搞不清楚是這次跑的）

> ⚠️ 日期會隨「今天」漂移。範例固定假設 `2026-06-01` 是 SFO→NYC 那天的第一個有航班的日期。實跑時請看 Date dropdown 顯示的第一個 Monday。

## Screenshot 約定

每個 scenario 在每個**頁面轉換**後都會抓一張視覺截圖，用來給人類（或 PR review）視覺驗收。

- **存放路徑**：`tmp/e2e-screenshots/` 底下（`tmp/*` 已被 `.gitignore`，不會進版本庫）
- **檔名規則**：`s{scenario}-{step}-{slug}.png`，例如 `s1-07-search-results.png`
- **重要**：傳給 `browser_take_screenshot` 的 `filename` 要寫成 `"tmp/e2e-screenshots/s1-02-home.png"`（相對 MCP CWD=專案根）；只寫檔名會掉到 repo 根目錄
- **看圖**：Finder 開 `tmp/e2e-screenshots/` 或 `open tmp/e2e-screenshots/` 指令；也可以用 `browser_take_screenshot` 的回傳值內嵌進對話

> 截圖是**人類看的**；自動化驗證請看 accessibility snapshot（`browser_snapshot()` 回傳的 yaml）— 那才是給 AI/test 比對用的結構化資料。

---

## Scenario 1 — Happy Path（最重要）

從首頁訂出一張 booking、看到 confirmation 頁面。

### Steps

| # | Action | Tool call | Expected |
|---|---|---|---|
| 1 | Navigate to homepage | `browser_navigate({ url: "http://localhost:3000" })` | Page title `Flight Booker`；URL `/` |
| 2 | 抓 accessibility snapshot 取得 element refs | `browser_snapshot()` | 看到 `h1 "✈️ Flight Booker"`、4 個 `combobox`、1 個 `button "Search"` |
| 3 | 📸 截圖：首頁 | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s1-02-home.png", type: "png" })` | 圖中應為 hero「✈️ Flight Booker」+ 空表單 |
| 4 | 選出發機場 | `browser_select_option({ target: <From combobox ref>, values: ["SFO"] })` | combobox 選定 `SFO — San Francisco` |
| 5 | 選抵達機場 | `browser_select_option({ target: <To combobox ref>, values: ["NYC"] })` | combobox 選定 `NYC — New York` |
| 6 | 選乘客數 | `browser_select_option({ target: <Passengers ref>, values: ["2"] })` | combobox 選定 `2` |
| 7 | 選日期（第一個有航班的日期） | `browser_select_option({ target: <Date ref>, values: ["2026-06-01"] })` | combobox 選定 `Mon, Jun 1, 2026`（label 跟著 Date.current 漂） |
| 8 | 📸 截圖：表單填好 | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s1-07-form-filled.png", type: "png" })` | 圖中 4 個 dropdown 都有值 |
| 9 | 送出搜尋 | `browser_click({ target: <Search button ref>, element: "Search" })` | URL 變 `/flights?departure_code=SFO&arrival_code=NYC&num_tickets=2&date=2026-06-01`；下方出現 `h2 "Available Flights"` |
| 10 | 抓新 snapshot | `browser_snapshot()` | 看到至少 1 個 `<article>` 含 radio button、flight info（`SFO → NYC`）、`Continue` 按鈕；hidden field `num_tickets=2` 仍在 |
| 11 | 📸 截圖：搜尋結果 | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s1-09-search-results.png", type: "png", fullPage: true })` | 圖中表單仍在上方、下方有 1+ 張 flight 卡片 |
| 12 | 選一個航班 | `browser_click({ target: <radio ref>, element: "first flight radio" })` | radio 變 checked |
| 13 | 進到 booking new | `browser_click({ target: <Continue button ref>, element: "Continue" })` | URL 變 `/bookings/new?flight_id=<id>&num_tickets=2`；看到 `h1 "👤 Passenger Information"` |
| 14 | 抓 snapshot | `browser_snapshot()` | 看到 1 張 flight summary card、**2 組** Passenger fieldset，每組各 1 個 Name + 1 個 Email |
| 15 | 📸 截圖：乘客表單 | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s1-12-passenger-form.png", type: "png", fullPage: true })` | 圖中應有 flight summary + 2 組空 Passenger 卡片 |
| 16 | 填第 1 位乘客 | `browser_fill_form({ fields: [{ name: "Passenger 1 Name", target: <ref>, type: "textbox", value: "Alice" }, { name: "Passenger 1 Email", target: <ref>, type: "textbox", value: "alice@example.com" }] })` | 兩欄位有值 |
| 17 | 填第 2 位乘客 | 類似上面，name=`Bob`、email=`bob@example.com` | 兩欄位有值 |
| 18 | 📸 截圖：乘客填完 | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s1-14-passengers-filled.png", type: "png", fullPage: true })` | 圖中 2 組欄位都有 Alice / Bob 的資料 |
| 19 | 送出訂位 | `browser_click({ target: <Confirm Booking ref>, element: "Confirm Booking" })` | URL 變 `/bookings/<6 碼大寫英數字>`；看到 `h1 "✅ Booking Confirmed"` |
| 20 | 抓 snapshot 驗收 | `browser_snapshot()` | 必須包含：`Your reference: <code>` 在 `<kbd>` 裡、`SFO → NYC`、`Alice`、`alice@example.com`、`Bob`、`bob@example.com`、`Search more flights` 連結 |
| 21 | 📸 截圖：confirmation 頁面（最重要） | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s1-16-confirmation.png", type: "png", fullPage: true })` | 圖中有 confirmation code（kbd 樣式）、flight info、2 位乘客、Search more flights 按鈕 |

### 額外驗證（可選）

- 用 `browser_evaluate({ function: "() => location.pathname" })` 驗證 URL 路徑符合 `/^\/bookings\/[A-Z0-9]{6}$/`
- 用 `browser_take_screenshot({ filename: "tmp/e2e-screenshots/happy-path.png" })` 留證
- 重整頁面 (`browser_navigate` 同 URL) 仍應看到同一張 booking（confirmation_code 是持久 ID）

---

## Scenario 2 — Empty Search Results

搜尋不存在的航班組合，應看到「No flights found」。

### Steps

| # | Action | Tool call | Expected |
|---|---|---|---|
| 1 | Navigate to `/` | `browser_navigate({ url: "http://localhost:3000" })` | 頁面載入 |
| 2 | 抓 snapshot | `browser_snapshot()` | 取得 element refs |
| 3 | 選 LAX（出發） | `browser_select_option(...)` | OK |
| 4 | 選 SFO（抵達） | `browser_select_option(...)` | OK |
| 5 | 選 1 人 | `browser_select_option(...)` | OK |
| 6 | 選 `2026-06-01`（fixture/seed 上 LAX→SFO 在 6/2，6/1 沒有） | `browser_select_option(...)` | OK |
| 7 | 送出 | `browser_click(<Search>)` | URL 帶 query；下方出現 `No flights found for your search.` |
| 8 | 驗證 | `browser_snapshot()` | **不應有** 任何 `radio` 或 `Continue` 按鈕；搜尋表單仍在頁面上方 |
| 9 | 📸 截圖：empty state | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s2-08-no-flights.png", type: "png", fullPage: true })` | 圖中為「No flights found...」訊息 + 上方搜尋表單 |

> 為什麼選 `LAX → SFO` 6/1？dev seed 與 test fixture 都沒有這個組合，能穩定回 empty。如果 base date 漂掉（Date.current 換月），請看 Date dropdown 裡有的日期，挑「不存在這條路線的那天」。

---

## Scenario 3 — Server-Side Validation Error

故意留空 passenger name，確認 server 驗證錯誤訊息能顯示。

### Steps

| # | Action | Tool call | Expected |
|---|---|---|---|
| 1–11 | 跟 Scenario 1 一樣到 booking new 頁面（這次選 1 位乘客） | （略） | 看到 1 組 passenger fieldset |
| 12 | 移除 HTML5 validation | `browser_evaluate({ function: "() => document.querySelectorAll('input[required]').forEach(el => el.removeAttribute('required'))" })` | 沒回傳值 |
| 13 | 只填 email、留空 name | `browser_fill_form({ fields: [{ ..., name: "Email", value: "noname@example.com" }] })` | email 欄位有值 |
| 14 | 改用原生送出避免 Turbo 攔截 | `browser_evaluate({ function: "() => document.querySelector('form').submit()" })` | form 直接 POST |
| 15 | 等錯誤訊息 | `browser_wait_for({ text: "Couldn't save your booking" })` | 文字出現 |
| 16 | 驗證 | `browser_snapshot()` | 看到 `Couldn't save your booking:` 與 `Name can't be blank`；URL 仍在 `/bookings`；DB 中 `Booking.count` 與 `Passenger.count` 沒漲（這部分要在 Rails console 額外驗，或從 test/controllers 已驗的事實推論） |
| 17 | 📸 截圖：錯誤訊息 | `browser_take_screenshot({ filename: "tmp/e2e-screenshots/s3-16-validation-error.png", type: "png", fullPage: true })` | 圖中應有 errors 區塊（`Couldn't save your booking:` + `Name can't be blank`）+ 原本的乘客表單 |

> 為何要繞兩層？
> - HTML5 `required="true"` 會被瀏覽器在送出前擋下
> - Turbo 也會在 fetch 前再驗一次表單合法性
>
> 用 `form.submit()` 直接呼叫 native API，**兩層都繞過**，server 才會收到非法的 POST，才能驗收後端錯誤路徑。

---

## Cleanup

```text
browser_close()                    # 關掉 playwright 瀏覽器
# 在執行 bin/dev 的 terminal 按 Ctrl+C 關掉 server
```

---

## 跟其他層測試的關係

| 測試類型 | 檔案 | 用途 |
|---|---|---|
| Model | `test/models/*` | 純 ActiveRecord（validations、associations、`Flight.search`） |
| Controller | `test/controllers/*` | 每個 endpoint 的行為（404、422、clamps、selection 保留） |
| Integration | `test/integration/booking_flow_test.rb` | 串多個 endpoint 的 happy path（不開瀏覽器） |
| **System** | **`test/system/booking_flow_test.rb`** | **Capybara + Selenium 自動跑這份 markdown 一樣的流程**（CI 友善） |
| **E2E (this doc)** | **`test/e2e/booking_flow.md`** | **Playwright MCP 驅動的視覺/互動驗收**（人類或 AI 照表操課） |

**寫程式時**：跑 system test 就夠（`bin/rails test:system`）。

**做 PR review、UI 大改、demo 給人看**：跑這份 markdown，能直接觀察畫面、抓螢幕截圖、走真人會走的路。
