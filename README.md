# TransactionHub

a Rails application that syncs bank account and credit card transactions from external APIs, deduplicates them, and provides a clean interface for browsing and categorizing them.

---

## what it does

- pulls transactions from paginated bank account and credit card endpoints
- normalizes inconsistent data (amounts, dates, descriptions) into a consistent format
- deduplicates transactions that appear multiple times with subtle differences
- stores a full audit trail of every sync run and every duplicate detected
- lets users browse, filter, sort, and categorize their transactions

---

## stack

- **Ruby** 3.2.2
- **Rails** 8.1
- **PostgreSQL** — primary database
- **Good Job** — background job processing (PostgreSQL-backed, no Redis needed)
- **Faraday** — HTTP client for external API calls
- **Hotwire** (Turbo + Stimulus) — frontend

---

## setup

```bash
bundle install
rails db:create db:migrate
```

create the initial user:

```bash
bin/rails runner "User.create!(name: 'Admin', email: 'admin@example.com')"
```

run the first sync to pull in accounts and transactions:

```bash
bin/rails runner "SyncJob.perform_now"
```

start the server:

```bash
bin/rails server
```

to process background jobs:

```bash
bundle exec good_job start
```

---

## data model

```
User
└── Account (bank or credit_card, one per external account)
    └── Transaction (normalized, deduplicated)
        └── DuplicateTransaction (record of every skipped duplicate)

CategoryGroup
└── Category (assigned to transactions)

SyncRun (audit log per sync execution)
```

accounts and transactions are uniquely identified by `(source_type, external_id)`. this composite key is the conflict target for upserts.

---

## sync pipeline

each sync runs through this sequence:

```
SyncJob
  → AccountSyncer       fetch + upsert all accounts from the API
  → Orchestrator        for each account:
      → ApiClient           paginate through all transaction pages
      → TransactionNormalizer   clean each raw record
      → FingerprintGenerator    generate a content hash
      → UpsertService       persist with deduplication
```

sync runs every 30 minutes via Good Job's cron scheduler (`config/recurring.yml`).

---

## data normalization

external APIs are inconsistent. the `TransactionNormalizer` is the single place that absorbs all of it before anything is stored.

| field | what the API sends | what gets stored |
|---|---|---|
| `amount_in_cents` | `"1,000.00"`, `"1000.0"`, or `100000` (integer) | always an integer in cents — `100000` |
| `description` | `"  Starbucks COFFEE  "`, `"starbucks coffee"` | stripped, collapsed whitespace, lowercased |
| `transacted_on` | UNIX timestamp (integer) or ISO 8601 string | `Date` object, always in UTC |
| `external_id` | `"uuid"`, `"id"`, `"transaction_id"` | string, stripped of whitespace |

amounts are stored as integer cents to avoid all float precision issues. `19.99 * 100` in floating point gives `1998.9999...` — rounding after multiplication gives the correct `1999`.

---

## deduplication

the API deliberately sends duplicates. the system handles two cases:

**exact re-fetch** — same `(account_id, external_id)` seen again. if the fingerprint matches, skip and record as a duplicate. if the fingerprint differs (content changed), update the existing record.

**near-duplicate** — different `external_id` but identical normalized content. the fingerprint catches this: `SHA256(account_id | amount_in_cents | description | transacted_on)`. if a matching fingerprint already exists, skip and record as a duplicate.

every skipped record is written to `duplicate_transactions` with the full raw payload, so nothing is silently dropped.

---

## sync observability

every sync execution creates a `SyncRun` record that tracks:

| counter | meaning |
|---|---|
| `records_fetched` | total raw records received from the API |
| `records_inserted` | new transactions written |
| `records_updated` | existing transactions updated (content changed) |
| `duplicates_skipped` | records skipped as duplicates |
| `malformed_count` | records rejected due to missing required fields |

counters are incremented live during the sync, so a run is inspectable even if it dies mid-way. the `error_log` field captures the exception and backtrace if the run fails.

---

## external API

| endpoint | description |
|---|---|
| `GET /bank_accounts` | list all bank accounts |
| `GET /credit_cards` | list all credit cards |
| `GET /bank_accounts/:uuid/transactions` | paginated transactions for a bank account |
| `GET /credit_cards/:uuid/transactions` | paginated transactions for a credit card |

authentication: `Authorization: finta-take-home` header on every request.

pagination uses a `page` query parameter. responses include a `pagination.has_next` boolean to indicate more pages.

---

## notes

the UI was designed and generated with AI assistance (Cursor). the architecture, data modeling, and sync logic decisions are intentional and my own — the UI was produced quickly to have something functional rather than hand-crafted.

---

## what's done vs. what's missing

### done
- idempotent sync with two-layer deduplication (exact + near-duplicate via fingerprint)
- defensive pagination with cycle detection and a max-pages cap
- normalization of inconsistent amounts, dates, and descriptions
- full audit trail: every sync run tracked with counters, every skipped duplicate recorded
- `(account_id, external_id)` composite key disambiguates UUIDs shared across bank and credit card sources
- manual "Sync now" trigger in the UI
- background sync every 30 minutes via Good Job cron
- transaction table with sorting by date, amount, and description
- clean data model with raw payload preserved on accounts and transactions

### not implemented (given time constraints)

**transaction filtering** — the UI has sorting but no filters. missing: source type, amount range, date range, text search, and category filter. the `TransactionQuery` object is the right place to add these — each filter would be an additional scope chained onto the base relation.

**categories** — the data model exists (`CategoryGroup`, `Category`, foreign key on transactions) but there is no seed data, no UI to assign a category to a transaction, and no UI to create new categories. the next step would be seeding Expenses (Meals, Travel, Software) and Income (Revenue, Interest), then adding an inline category selector on each transaction row.

**pagination** — the transaction list loads all records. with real data volumes this needs either page-based pagination (Pagy) or infinite scroll via a Turbo Stream.

**incremental sync** — the API supports a `created_after` UNIX timestamp parameter. the sync currently fetches all pages every run. storing the last synced timestamp per account and passing it as `created_after` would make syncs significantly faster.

**retry logic** — transient API failures raise immediately. a retry with exponential backoff (Good Job supports this natively via `retry_on`) would make the sync more resilient.

**tests** — no test coverage exists. the service objects are designed to be testable in isolation (pure inputs/outputs, no global state), so unit tests for `TransactionNormalizer`, `FingerprintGenerator`, and `UpsertService` would be the highest-value starting point.
