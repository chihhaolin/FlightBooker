# Flight Booker

The Odin Project — [Ruby on Rails Flight Booker](https://www.theodinproject.com/lessons/ruby-on-rails-flight-booker) 練習實作。

練習重點：下拉選單與日期 select 的 prepopulate、radio buttons、`fields_for` + `accepts_nested_attributes_for`、用 GET 帶 query params 做搜尋。

**狀態**：7 個 tier 全部完成，端到端可運作（搜尋 → 選航班 → 填乘客 → 看 confirmation）。額外加上訂位確認信功能（letter_opener 在 dev 自動開信、每位乘客一封）。詳見 [`docs/progress.md`](docs/progress.md)。

## Stack

- Ruby 3.4.6 / Rails 8.1.3
- SQLite3
- Hotwire (Turbo + Stimulus) + Importmap + Propshaft
- Solid Queue / Solid Cache / Solid Cable
- [Pico.css](https://picocss.com) v2 via CDN（semantic HTML 自動上樣式）
- Kamal + Thruster（部署）
- [letter_opener](https://github.com/ryanb/letter_opener)（development 環境的 mailer preview）

## Setup

```bash
bin/setup          # bundle install + db:prepare + 清 logs/tmp + 啟動 server
# 或
bin/setup --skip-server
bin/dev            # 啟動 server
```

## 常用指令

```bash
bin/rails test                              # model + controller + integration tests（不含 system）
bin/rails test test/                        # 全部測試（含 system）
bin/rails test:system                       # 只跑 system tests（headless Chrome）
bin/rails test test/models                  # 只跑 model tests
bin/rails db:migrate                        # 跑 migration
bin/rails db:seed:replant                   # 清空並重灌 seed（idempotent）
bin/rubocop                                 # lint（omakase 風格）
bin/ci                                      # 在本地跑完整 CI pipeline
```

## 文件

- [`docs/project.md`](docs/project.md) — 題目描述（從 The Odin Project 翻過來的版本）
- [`docs/progress.md`](docs/progress.md) — Tier 進度追蹤
- [`docs/mailer.md`](docs/mailer.md) — 訂位確認信 extension 的題目描述
- [`CLAUDE.md`](CLAUDE.md) — 給 Claude Code 用的專案地圖
- [`test/e2e/booking_flow.md`](test/e2e/booking_flow.md) — Playwright MCP E2E runbook（視覺驗收 / 手動 QA；截圖落在 `tmp/e2e-screenshots/`）
