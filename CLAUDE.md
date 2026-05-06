# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project state

Rails 8.1.3 / Ruby 3.4.6 implementation of The Odin Project's **Flight Booker** exercise. Spec lives in `docs/project.md` (Traditional Chinese); progress is tracked tier-by-tier in `docs/progress.md`.

Implemented so far (Tier 1 → Tier 4):

**Data layer (Tier 1+2):**
- 4 models: `Airport`, `Flight`, `Booking`, `Passenger` (see `app/models/`)
- Migrations enforce NOT NULL on every business column, unique index on `airports.code` and `bookings.confirmation_code`, FK on both Flight references using `to_table: :airports`
- `Booking#confirmation_code` auto-generated (6-char uppercase alphanumeric) via `before_validation :generate_confirmation_code, on: :create` — preserved if explicitly set
- `Flight.duration` is **integer minutes** (source of truth); `end_time` should be derived as `start_time + duration.minutes`, never stored
- Seeds (`db/seeds.rb`) idempotent: 4 airports (SFO/NYC/LAX/ORD), 21 flights across 5 dates anchored to `Date.current.next_month.beginning_of_month`. Uses `Time.zone.local(...)` to avoid Date#to_time pulling in local TZ and crossing UTC boundaries

**Search flow (Tier 3+4):**
- `root` → `flights#index`; `resources :flights, only: [:index]` and `resources :bookings, only: [:new]`
- `FlightsController#index` always renders the search form; when `departure_code`, `arrival_code`, and `date` are all present, also runs `Flight.search` and renders results below the form on the same page
- `Flight.search(departure_code:, arrival_code:, date:)` returns `none` defensively for blank/invalid input (bad date string, unknown airport code) — never raises
- TZ-correct date matching: `parsed_date.in_time_zone.beginning_of_day..end_of_day` aligns with seed times stored via `Time.zone.local(...)`
- Search form (GET to `flights_path`) preserves selections via `params[...]` + `options_for_select`; result form (GET to `new_booking_path`) has a radio per flight + hidden `num_tickets` pass-through
- `BookingsController` is **not yet implemented** — the `:new` route exists so the form's `new_booking_path` resolves, but hitting it raises `uninitialized constant BookingsController` (Tier 5 builds it)

**UI:**
- Pico.css v2 via CDN in `app/views/layouts/application.html.erb`; layout wraps content in `<main class="container">`. Views use semantic HTML (`<article>`, `<label>`-wrapped inputs, Pico's `<div class="grid">` for two-column rows) — no class soup, no custom CSS file beyond the empty `application.css`
- `FlightsHelper#duration_in_hours_minutes(minutes)` formats integer minutes as `"5h 30m"` / `"2h"` / `"45m"` for the result list

Not yet built: `BookingsController`, the booking new/create flow with `fields_for` + `accepts_nested_attributes_for`, `Booking#show`, `to_param` override on Booking.

## Common commands

```bash
bin/setup              # install gems, prepare DB, clear logs/tmp, then start server
bin/setup --skip-server  # same as above without booting the server (used by CI)
bin/dev                # start the Rails server (alias for bin/rails server)

bin/rails test                                 # run the full test suite
bin/rails test test/models/foo_test.rb         # run a single test file
bin/rails test test/models/foo_test.rb:42      # run a single test by line number
bin/rails test:system                          # run Capybara/Selenium system tests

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

**Testing:** Minitest (Rails default), with fixtures in `test/fixtures/`. Capybara + Selenium are available for system tests under `test/system/` (directory not yet created).
