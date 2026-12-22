# Bank-Exit

A voluntary, non-partisan collective whose aim is to offer legal, peaceful and sovereign tools to as many citizens as possible, to enable banking emancipation and resilience.

<p align="center">
  <img src="app/assets/images/pwa/icon-en-512x512.png" width="200" height="200" alt="Bank-Exit logo">
  <img src="app/assets/images/pwa/icon-fr-512x512.png" width="200" height="200" alt="Logo Sortie de Banque">
</p>

## 📌 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Getting Started](#️-getting-started)
- [Available Commands](#-available-commands)
- [ENV vars](#-env-vars)
- [Merchant Data](#-merchant-data)
- [Map Routing](#-map-routing)
- [Public API](#-public-api)
- [Internationalization](#-internationalization)
- [Tutorials](#-tutorials)
- [Assets and Media](#️-assets-and-media)
- [Running Tests](#-running-tests)
- [Contributing](#-contributing)
- [License](#-license)

## ✨ Features

- Interactive map of merchants accepting **Bitcoin** (on-chain and Lightning), **Monero**, **Ġ1 (June)**, **gold** and **silver**
- Directory of professionals who accept these payment methods, with comments and ratings
- Merchant opening hours parsed from OpenStreetMap, with the current state (open / closed)
- Itineraries to a merchant and GPX export of the map
- Statistics about the merchants (by coin, country, category, ...)
- Dedicated **Pro Space** to assist businesses in offering crypto payments in-store
- Blog and tutorials section to educate users and merchants
- Installable **Progressive Web App** (PWA)
- Public, read-only JSON API
- Administration space: merchants synchronization, contents, jobs ([Mission Control](https://github.com/rails/mission_control-jobs)), analytics and Nostr publications

## 🧰 Tech Stack

### 🛠️ Backend

- [**Ruby on Rails**](https://rubyonrails.org/) — Full-stack web framework optimized for productivity.
- [**Solid Queue**](https://github.com/rails/solid_queue) — Active Job adapter using the database as a durable queue backend.
- [**Solid Cable**](https://github.com/rails/solid_cable) — Action Cable adapter backed by the database.
- [**Solid Cache**](https://github.com/rails/solid_cache) — In-database caching engine integrated with Rails.
- [**Action Policy**](https://actionpolicy.evilmartians.io/) — Authorization of the admin and API actions.
- [**Mobility**](https://github.com/shioyama/mobility) — Translation of the database contents.

### 🗄️ Database

- [**SQLite**](https://www.sqlite.org/index.html) — Lightweight, serverless SQL database.

### 🖥️ Frontend

- [**Hotwire**](https://hotwired.dev/) — Modern HTML-over-the-wire framework for reactive UIs.
  - [**Turbo**](https://turbo.hotwired.dev/) — Speeds up navigation and updates without full page reloads.
  - [**Stimulus**](https://stimulus.hotwired.dev/) — Lightweight JavaScript framework to enhance HTML behavior.
- [**Importmap**](https://github.com/rails/importmap-rails) — Load JavaScript modules directly in the browser, no bundler and no `package.json`.
- [**Tailwind CSS**](https://tailwindcss.com/) and [**DaisyUI**](https://daisyui.com/) — Utility-first CSS and its component library.
- Charts are built with plain HTML and CSS, without any JavaScript charting library.

### 🚀 Deployment

- [**Kamal**](https://kamal-deploy.org/) — Lightweight Docker-based deployment tool maintained by the Rails team.
- [**Thruster**](https://github.com/basecamp/thruster) — HTTP/2 proxy with asset caching and compression in front of Puma.

### 🧪 Testing

- [**Minitest**](https://guides.rubyonrails.org/testing.html) — Rails default testing framework, used for all the new tests (`test/`).
- [**openapi_first**](https://github.com/ahx/openapi_first) — Contract tests of the API against its OpenAPI description.

### 🧹 Other Tools

- [**RuboCop**](https://github.com/rubocop/rubocop) — Ruby code linter and formatter following community conventions.
- [**Herb**](https://herb-tools.dev/) — ERB views linter and formatter (configured in [.herb.yml](.herb.yml)).
- [**Brakeman**](https://brakemanscanner.org/) and [**bundler-audit**](https://github.com/rubysec/bundler-audit) — Security analysis of the code and the gems.

### 📦 In-house libraries

Some small features are implemented in [lib/](lib) instead of depending on a gem: opening hours parsing and checking, OSRM text instructions, Markdown rendering, auto-linking, JSON diff and highlighting, HTML/CSS charts, feature flags, retries, ...

## ⚙️ Getting Started

### Prerequisites

- **Ruby (see [.ruby-version](.ruby-version))**  
  Recommended installation method: [mise](https://mise.jdx.dev/lang/ruby.html) — a minimal, fast, and dependable Ruby installer.  
  See the official Rails guide for details: [Installing Ruby on Rails](https://guides.rubyonrails.org/install_ruby_on_rails.html#installing-ruby)

- **SQLite 3**

### Installation

```bash
git clone https://github.com/Bank-Exit/bank_exit
cd bank_exit

# Default setup, no merchants sync, then start the development server
bin/setup

# Fetch all merchants from the Overpass API
bin/setup --sync-merchants

# Same as above but skip the country assignment that would take hours
bin/setup --sync-merchants --skip-countries
```

Other `bin/setup` flags:

- `--reset` – Reset the database (drop, create, load the schema and the seeds).
- `--skip-server` – Do not start the development server at the end of the setup.

> [!TIP]
> The website is now ready to be accessed at http://localhost:3000 ! 🎉

> [!WARNING]
> `bin/setup --sync-merchants` would take hours because an individual geocoding call is involved for each row to get the country code.  
> To speed up the process, use the `--skip-countries` flag.

## 💻 Available Commands

- `bin/setup` – Initial setup of the Rails project including dependencies, ENV, database, ...
- `bin/dev` – Start the processes defined in [Procfile.dev](Procfile.dev) (web and css)
- `bin/rails server` – Start the Rails server only
- `bin/rails db:migrate` – Run the database migrations
- `bin/rails sitemap:refresh:no_ping` – Regenerate the sitemap
- `bin/ci` – Run the full CI locally (see [Running Tests](#-running-tests))
- `bundle exec chusaku` – Annotate Rails controllers with route info
- `bundle exec annotaterb models` – Annotate models with their schema (done automatically after `db:migrate` in development)

In development, sent emails can be read at http://localhost:3000/letter_opener.

## 🌿 ENV vars

Refer to the [Wiki article](https://github.com/Bank-Exit/bank_exit/wiki/ENV-variables) to configure environments variables.

## 🏪 Merchant Data

Merchant data that populate the map are retrieved from the [Overpass](https://overpass-turbo.eu/) API.

Recurring tasks, managed by [Solid Queue](https://github.com/rails/solid_queue#recurring-tasks) and declared in [config/recurring.yml](config/recurring.yml):

- every 6 hours, the merchants are synchronized with OpenStreetMap;
- every day, the outdated merchants are cleared;
- every day, the sitemap is regenerated.

Each synchronization and its steps (with the Overpass retries) are tracked in the admin space, where a manual synchronization can also be started, after a minimum delay since the last one.

## 🧭 Map Routing

Itineraries are calculated by the [OSRM Routing API](https://project-osrm.org/docs/v5.5.1/api), which detects the fastest way by car.

Addresses autocomplete is fetched from the Nominatim API through the [geocoder gem](https://github.com/alexreisner/geocoder).

## 🔌 Public API

A read-only JSON API is available under `/api/v1`, serialized with [Blueprinter](https://github.com/procore-oss/blueprinter) and authenticated by API tokens (`Authorization: Bearer <token>`), created in the admin space.

Its OpenAPI description, [swagger/v1/swagger.yaml](swagger/v1/swagger.yaml), is written by hand and must be updated with any change of the API. It is:

- browsable with [Scalar](https://scalar.com) at http://localhost:3000/api-docs, and served as YAML at `/api-docs/v1/swagger.yaml`;
- checked by the API tests: [openapi_first](https://github.com/ahx/openapi_first) validates the requests and responses against it (`assert_api_conform`), and other tests check that its fixed values (locales, coins, countries, ...) match the code.

## 🌐 Internationalization

The website is available in English, French, German, Italian and Spanish.

Refer to the [Wiki article](<https://github.com/Bank-Exit/bank_exit/wiki/Internationalization-(i18n)>) to add or update a new locale.

## 🎓 Tutorials

Refer to the [Wiki article](https://github.com/Bank-Exit/bank_exit/wiki/Tutorials-Configuration-Documentation) to add or update a tutorial article.

## 🖼️ Assets and Media

- Most background images are coming from [Unsplash](https://unsplash.com) ([Unsplash License](https://unsplash.com/license)).
- Illustrations of the projects, blog posts, tutorials and country pages are generated with AI.
- SVG icons are taken from [Lucide icons](https://lucide.dev).
- Map markers are extracted from [spritesheet.svg](public/map/spritesheet.svg), which comes from [BTC Map](https://github.com/teambtcmap/btcmap.org) (AGPLv3).
- Contact brands icons are coming from official websites, Wikipedia, [Font Awesome Free](https://fontawesome.com/license/free) (CC BY 4.0) or [Simple Icons](https://simpleicons.org) (CC0).

## 🧪 Running Tests

Before submitting any changes, please ensure the whole CI passes:

```bash
bin/ci
```

It runs, as defined in [config/ci.rb](config/ci.rb): RuboCop, Herb, bundler-audit, the importmap audit, Brakeman, the Minitest and the seeds.

Suites can also be run on their own:

```bash
bin/rails test
```

## 🤝 Contributing

We welcome contributions!

- Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a pull request.
- Look for issues labeled `good first issue` or `help wanted`.

## 📄 License

The source code of this project is licensed under the **GNU Affero General Public License v3.0 (AGPLv3)**.
See the [LICENSE](LICENSE) file for the full license text and details.

The AGPLv3 license ensures that the source code and any modifications remain open and that users interacting with the software over a network can receive the source code.

The contents of the Collective (texts, articles, tutorials and visuals) are licensed under [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Third-party elements keep their own license: see [THIRD_PARTY_LICENSES.md](THIRD_PARTY_LICENSES.md) for the code and [Assets and Media](#️-assets-and-media) for the images. The merchant data is © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), under the [ODbL](https://opendatacommons.org/licenses/odbl/).
