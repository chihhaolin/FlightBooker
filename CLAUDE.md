# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project state

Rails 8.1.3 / Ruby 3.4.6 implementation of The Odin Project's **Flight Booker** exercise. Spec lives in `docs/project.md` (Traditional Chinese); progress is tracked tier-by-tier in `docs/progress.md`.

All 7 tiers are complete; the booking flow runs end-to-end. A separate mailer extension (per `docs/mailer.md`) sends a confirmation email to each Passenger on booking. Key implementation details below — anything not mentioned here should be derivable from the code.

**Data layer (Tier 1+2):**
- 4 models: `Airport`, `Flight`, `Booking`, `Passenger` (see `app/models/`)
- Migrations enforce NOT NULL on every business column, unique index on `airports.code` and `bookings.confirmation_code`, FK on both Flight references using `to_table: :airports`
- `Booking#confirmation_code` auto-generated (6-char uppercase alphanumeric) via `before_validation :generate_confirmation_code, on: :create` — preserved if explicitly set
- `Booking#to_param` returns `confirmation_code`, so `redirect_to @booking` produces `/bookings/ABC123` and `BookingsController#show` finds via `find_by!(confirmation_code: params[:id])`
- `Flight.duration` is **integer minutes** (source of truth); `end_time` should be derived as `start_time + duration.minutes`, never stored
- Seeds (`db/seeds.rb`) idempotent: 4 airports (SFO/NYC/LAX/ORD), 21 flights across 5 dates anchored to `Date.current.next_month.beginning_of_month`. Uses `Time.zone.local(...)` to avoid Date#to_time pulling in local TZ and crossing UTC boundaries

**Search flow (Tier 3+4):**
- `root` → `flights#index`; `resources :flights, only: [:index]` and `resources :bookings, only: [:new, :create, :show]`
- `FlightsController#index` always renders the search form; when `departure_code`, `arrival_code`, and `date` are all present, also runs `Flight.search` and renders results below the form on the same page
- `Flight.search(departure_code:, arrival_code:, date:)` returns `none` defensively for blank/invalid input (bad date string, unknown airport code) — never raises
- TZ-correct date matching: `parsed_date.in_time_zone.beginning_of_day..end_of_day` aligns with seed times stored via `Time.zone.local(...)`
- Search form (GET to `flights_path`) preserves selections via `params[...]` + `options_for_select`; result form (GET to `new_booking_path`) has a radio per flight + hidden `num_tickets` pass-through

**Booking flow (Tier 5+6+7):**
- `BookingsController#new` looks up the flight via `Flight.find(params[:flight_id])` (404 on miss), clamps `num_tickets` to `1..PASSENGER_LIMIT (4)`, and `build`s that many empty passengers on `@booking`
- `Booking` declares `accepts_nested_attributes_for :passengers`; strong params permit `passengers_attributes: [:name, :email]`
- `#create` redirects to show on success (using confirmation_code via `to_param`), or re-renders `:new` with status `:unprocessable_entity` on failure — `@flight` and `@num_tickets` are set on the failure branch so the view can render normally
- `#show` finds via `find_by!(confirmation_code:)` (404 on miss); page shows confirmation code in `<kbd>`, flight summary, and all passengers

**UI:**
- Pico.css v2 via CDN in `app/views/layouts/application.html.erb`; layout wraps content in `<main class="container">`. Views use semantic HTML (`<article>`, `<label>`-wrapped inputs, Pico's `<div class="grid">` for two-column rows) — no class soup, no custom CSS file beyond the empty `application.css`
- `FlightsHelper#duration_in_hours_minutes(minutes)` formats integer minutes as `"5h 30m"` / `"2h"` / `"45m"` — used by both flight result cards and the booking show page (Rails auto-includes all helpers across views)

**Mailer (extension):**
- `PassengerMailer#confirmation_email(passenger)` renders both `.html.erb` and `.text.erb` views from `app/views/passenger_mailer/`. Mailer declares `helper :flights` because ActionMailer does **not** auto-include app helpers — needed so the views can call `duration_in_hours_minutes`
- Triggered via `Passenger#after_create_commit :send_confirmation_email` → `deliver_later`. Defined on Passenger (not Booking) so nested-attribute creation, console `Passenger.create`, and any future code path all dispatch consistently. Uses `_commit` (not `after_create`) to avoid race conditions / sending mail for a booking that ultimately rolls back
- Development uses `letter_opener` (gem in `:development` group; `config.action_mailer.delivery_method = :letter_opener` in `development.rb`). Each delivery writes `tmp/letter_opener/<timestamp>/{rich,plain}.html` and launches the OS default browser
- ActiveJob adapter is the Rails default `:async` in dev (no `bin/jobs` needed) and `:solid_queue` in prod
- **Production SMTP is NOT yet wired.** `production.rb`'s `smtp_settings` block is still commented out and `default_url_options[:host]` is the stock `example.com`. Deploying would silently fail to send (or raise, depending on `raise_delivery_errors`) until SMTP credentials are added via `bin/rails credentials:edit` and that block is uncommented

## Common commands

```bash
bin/setup              # install gems, prepare DB, clear logs/tmp, then start server
bin/setup --skip-server  # same as above without booting the server (used by CI)
bin/dev                # start the Rails server (alias for bin/rails server)

bin/rails test                                 # model + controller + integration (excludes system)
bin/rails test test/                           # everything including system
bin/rails test test/models/foo_test.rb         # run a single test file
bin/rails test test/models/foo_test.rb:42      # run a single test by line number
bin/rails test:system                          # only system tests (headless Chrome)

bin/rubocop            # lint (rubocop-rails-omakase)
bin/brakeman           # static security analysis
bin/bundler-audit      # gem CVE audit
bin/importmap audit    # JS dependency audit
bin/ci                 # run the full CI pipeline locally (see config/ci.rb)
```

CI (`config/ci.rb` and `.github/workflows/ci.yml`) runs: rubocop → bundler-audit → importmap audit → brakeman → `bin/rails test` → `db:seed:replant`. System tests are defined in CI but the local `bin/ci` step is commented out.

## Architecture notes

**Stack choices that affect how to build features here:**

- **Database: SQLite for everything.** Production uses four separate SQLite databases (`primary`, `cache`, `queue`, `cable`) under `storage/`, each with its own migrations path (`db/cache_migrate`, `db/queue_migrate`, `db/cable_migrate`). When generating new migrations for app models, they go to `db/migrate` against the `primary` DB — do not touch the other three migration paths unless modifying Solid Cache/Queue/Cable internals.
- **Solid Queue / Solid Cache / Solid Cable** replace Redis. Background jobs run in-process via Solid Queue (`bin/jobs` to run a worker; configured in `config/queue.yml` and `config/recurring.yml`). No Redis dependency.
- **Frontend: Hotwire + Importmap + Propshaft.** No Node.js, no bundler — JS dependencies are pinned in `config/importmap.rb` and served as ES modules. Stimulus controllers live under `app/javascript/controllers/`. Use Turbo Frames/Streams for partial updates rather than reaching for a SPA framework.
- **Asset pipeline is Propshaft**, not Sprockets — assets are served as-is with digest fingerprinting, no preprocessing chain.
- **Deployment: Kamal + Thruster.** `config/deploy.yml` defines the Docker-based deploy; Thruster sits in front of Puma for HTTP caching/compression. `Dockerfile` is production-oriented (multi-stage, runs as non-root).

**Style:** rubocop-rails-omakase (Rails team's opinionated defaults). `.rubocop.yml` only inherits the gem and adds no overrides — match the omakase style when writing new code.

**Testing:** Minitest (Rails default), fixtures in `test/fixtures/`. Five layers:
- `test/models/` — pure ActiveRecord (validations, associations, scopes/class methods like `Flight.search`)
- `test/controllers/` — request specs using `ActionDispatch::IntegrationTest` (the modern controller test base); per-endpoint behavior incl. 404, 422, clamps, selection preservation
- `test/integration/booking_flow_test.rb` — browserless end-to-end of the booking flow at request layer (cheap smoke test, no Selenium needed)
- `test/system/booking_flow_test.rb` — Capybara + Selenium headless Chrome covering the same flow + empty-search state + server-side validation surface (driver auto-managed by Selenium Manager — no chromedriver setup needed). The validation-error case uses native `form.submit()` to bypass HTML5 `required` + Turbo intercept; production users still get the nice browser-side validation
- `test/e2e/booking_flow.md` — Playwright MCP runbook (markdown, not auto-run by `bin/rails test`). Three scenarios with explicit `browser_*` calls + screenshot rows; intended for visual/PR review and manual QA. Screenshots write to `tmp/e2e-screenshots/` (gitignored via `tmp/*`); MCP `filename` arg is relative to MCP CWD = repo root, so paths must include the `tmp/e2e-screenshots/` prefix or files land in the repo root. Playwright MCP server is configured in `.mcp.json`
