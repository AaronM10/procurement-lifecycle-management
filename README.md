# Procurement & Lifecycle Management

A web app that manages the full lifecycle of procurement at a university: from a staff member raising a purchase request, through triage, risk tiering and agreement, to vendor contracts and reporting. Built by a student team for the **University of Sheffield procurement team** as a client project.

**Stack:** Ruby on Rails 8 · PostgreSQL · RSpec · Delayed Job · Shakapacker/Bootstrap · Capistrano

---

## Features

- **Request workflow.** Staff submit procurement requests (goods, services or both) with budget, deadline and social value / sustainability details. Each request moves through clear statuses: received → triage → awaiting agreement → contract.
- **Triage and risk tiering.** The procurement team triages each request, picks a procurement route (e.g. full tender or direct award) and assigns a risk tier from 1 to 3. A separate risk tiering tool supports the decision.
- **Agreements and contracts.** Record the agreed budget, route and timeline, then create a contract linked to a vendor, with start/end dates and validation throughout.
- **Vendor management.** A vendor directory organised by category (IT, Facilities & Estates, Research Equipment and more).
- **Role-based access.** Four roles (Admin, Procurement, Requester, Restricted), each with permissions enforced by CanCanCan and its own dashboard.
- **KPIs and reports.** Average turnaround times for requests and triage, overall, per procurement team member, by month and by year.
- **Automated emails.** Background jobs send notifications when contracts are reviewed, approved or rejected and when requests change.
- **University login.** Single sign-on through CAS/LDAP, alongside standard Devise sign-in.
- **Tested.** 32 RSpec test files covering models, requests, mailers, routing and full browser-based feature tests (headless Chrome).

---

## Architecture

```
Requester ──► Request ──► Triage (route + risk tier) ──► Agreement ──► Contract ◄── Vendor
                │                                                        │
                └──────────── emails via Delayed Job ◄───────────────────┘

Users (role) ──► CanCanCan Ability ──► role dashboards · reports · user management
```

---

## Running locally

### Ruby version

This project is working with:

- Ruby `3.4.5`
- Rails `8.0.2.1`

### System dependencies

You need these tools installed on your machine:

- Ruby
- Bundler
- Node.js
- Yarn
- PostgreSQL

On Ubuntu, a typical setup is:

```bash
sudo apt update
sudo apt install postgresql postgresql-contrib libpq-dev
```

### Configuration

Install the project dependencies:

```bash
bundle install
yarn install
```

### Database creation

Start PostgreSQL first.

If you are using a normal Linux system:

```bash
sudo service postgresql start
```

If your PostgreSQL user does not exist yet, create it.

```bash
sudo -u postgres createuser -s my_name
```

Create the databases:

```bash
createdb project_development
createdb project_test
```

### Database initialization

Prepare the database:

```bash
bin/rails db:prepare
```

Add the seed data:

```bash
bin/rails db:seed
```

The seed file creates example users for each role.

### How to run the project

The easiest way is:

```bash
./start.sh
```

This script will:

- install missing gems
- install missing JavaScript packages
- prepare the database
- seed the database
- start the delayed job worker
- start the Shakapacker dev server
- start the Rails server

After that, open:

- `http://localhost:3000`

To stop the project, press `Ctrl+C`.

### Manual run commands

If you want to start each part by hand, use these commands in separate terminals:

Backend:

```bash
bin/rails server
```

Frontend:

```bash
bin/shakapacker-dev-server
```

Background jobs:

```bash
bundle exec bin/delayed_job start
```

Stop background jobs:

```bash
bundle exec bin/delayed_job stop
```

### Test suite

Run all tests with:

```bash
bundle exec rspec
```

### Services used

This project uses:

- PostgreSQL for the database
- Delayed Job for background jobs
- Shakapacker for frontend assets

### Useful files

- `start.sh` - starts the whole project
- `config/database.yml` - database settings
- `db/seeds.rb` - sample seed data

### Deployment

Deployment files are already in the project under `config/deploy/`.

Before deployment, make sure you update:

- Sentry settings
- server names
- demo URL

Set `SENTRY_DSN`, the server names in `config/deploy/*.rb` and the app URL in `config/environments/*.rb` for your own environment.
