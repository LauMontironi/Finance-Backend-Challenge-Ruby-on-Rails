# Finance Backend Challenge — Ruby on Rails

A backend API built with Ruby on Rails that models a simplified payment platform where merchants receive payouts for orders processed through the platform. For each order, a commission is calculated and deducted from the merchant's payout.

---

## Context

This project started as a take-home challenge and was extended independently to explore more complex financial workflows. It combines a finance background with backend engineering — modelling concepts like commission calculation, payout reconciliation, and payment status tracking.

---

## Tech Stack

- Ruby on Rails 8.1
- SQLite (development & test)
- Minitest (testing)

---

## Domain Model

**Merchant** — a business that sells through the platform
**Order** — a purchase made by a shopper, belonging to a merchant
**Commission** — calculated per order based on amount, deducted from the merchant payout

### Commission Rates

| Order Amount | Rate  |
| ------------ | ----- |
| Below €50    | 1.00% |
| €50 – €300   | 0.95% |
| €300 or more | 0.85% |

All commission amounts are calculated using `BigDecimal` to avoid floating point precision errors.

---

## Endpoints

### Merchants

```
GET    /merchants                        # List all merchants
GET    /merchants/:reference             # Show merchant by reference
POST   /merchants                        # Create merchant
```

### Orders

```
GET    /merchants/:reference/orders      # List orders for a merchant
POST   /merchants/:reference/orders      # Create order for a merchant
PATCH  /orders/:id/status               # Update order status
```

### Commissions

```
GET    /merchant/:reference/commission   # Calculate total commission (no save)
POST   /merchant/:reference/commission  # Store commissions for processed orders
```

### Payouts

```
GET    /merchants/:reference/payouts                      # Pending payouts summary
PATCH  /merchants/:reference/payouts/mark_paid            # Mark commissions as paid
GET    /merchant/:reference/payouts/weekly_summary        # Weekly breakdown
```

---

## Key Design Decisions

**Commission calculation is isolated in a service object** (`CommissionCalculator`) to keep the logic testable and separate from HTTP concerns.

**The `POST /commission` endpoint only processes orders that are `processed` and don't yet have a commission** — preventing duplicates via a `LEFT OUTER JOIN` query.

**`ActiveRecord::Base.transaction`** wraps commission creation so that if any single commission fails, none are saved — ensuring consistency.

**Payout calculations use SQL aggregation** (`SUM` with `JOIN`) instead of loading records into Ruby, avoiding N+1 queries.

**`BigDecimal` is used throughout** for all financial calculations to avoid floating point rounding errors.

---

## Setup

```bash
bin/setup
bin/rails server
```

To seed sample data:

```bash
bin/rails db:seed
```

To run the test suite:

```bash
bin/rails test
```

---

## What I'd Improve

- Migrate to PostgreSQL for production use (better decimal handling, `DATE_TRUNC` for weekly grouping in SQL)
- Add pagination to list endpoints
- Add a proper `Payout` model to track payment history with timestamps
- Move date range logic to a shared concern to avoid duplication across controllers
- Add request specs with more edge cases (concurrent requests, large batches)
- Process commissions in background jobs for large merchant volumes

---

## AI Usage

Claude was used as learning tools throughout this project — to understand Ruby/Rails patterns coming from a Python background, to debug errors, and to think through financial domain logic. All decisions, architectural choices, and understanding of the code are my own.
