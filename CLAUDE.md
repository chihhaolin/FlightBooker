# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project state

This is a freshly generated Rails 8.1.3 application (Ruby 3.4.6) named **FlightBooker** — likely The Odin Project's Flight Booker exercise. It currently contains only the default Rails skeleton: no models, no migrations (`db/` has no `schema.rb`), no business controllers, and `config/routes.rb` only declares the `/up` health check. Treat the codebase as a blank slate to build on.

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
