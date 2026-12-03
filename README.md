# NovaCare Occupancy Control — Replication Package

This directory contains the reproducible artifacts supporting the paper:
**"A Unified PostgreSQL-Based Concurrency Control Mechanism for Appointment Slot Reservations in Digital Healthcare Systems"** (FIT.IUH SSRC 2026).

## Contents

- `schema_snapshot.sql` — Exact PostgreSQL 16.14 DDL catalog exported via `pg_dump --schema-only` immediately after schema synchronization.
- `PAPER_EXPERIMENT_SUMMARY.json` — Environment metadata (PostgreSQL version, `SHOW transaction_isolation`, `max_connections`, Prisma pool settings, source SHA-256 hashes) and aggregated per-scenario metrics (including 95% Clopper–Pearson exact binomial CIs, throughput, and winner/conflict latency splits).
- `PAPER_EXPERIMENT_TRIALS.csv` — Flat per-trial raw dataset (725 trials / 9,815 service calls across V0 baselines, integrated V1 scenarios, multi-slot deadlock checks, isolation levels, and GUO/OCC comparators; synthetic fixtures only, no real patient data).
- `PAPER_EXPERIMENT_RESULTS.json` — Full structured experimental output including per-call latency arrays and error samples.

## Exact Reproduction Steps

1. Start the isolated PostgreSQL 16 container (`nova-care-backend/docker-compose.yml`):
   ```powershell
   docker compose -f nova-care-backend/docker-compose.yml up -d
   ```
2. Install dependencies and generate the Prisma client (`v6.2.1`):
   ```powershell
   cd nova-care-backend
   npm ci
   npx prisma generate
   ```
3. Synchronize the schema on the clean PostgreSQL database:
   ```powershell
   npx prisma db push --force-reset --skip-generate
   ```
4. Export the exact catalog snapshot (optional verification):
   ```powershell
   docker exec novacare_paper_postgres pg_dump -U postgres -d nova_care_paper --schema-only > ../paper/supplementary/schema_snapshot.sql
   ```
5. Execute the full reproducible benchmark suite (with automatic per-trial cleanup):
   ```powershell
   .\node_modules\.bin\ts-node.cmd -r tsconfig-paths/register -r dotenv/config --transpile-only test/occupancy-paper-repro.harness.ts
   ```
