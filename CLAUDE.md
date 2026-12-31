# Music Store Database

A databases course project: a music store with customers, employees, items and purchases.
Express 5, Handlebars, MariaDB with stored procedures. The app is in `projectnode/`.

## Commands

- Database: `docker compose up -d --wait` in this folder. It loads `DDL.sql`, `PL.sql` and the sample data the first time.
- App, in `projectnode/`: `cp .env.example .env`, `npm install`, `npm start`, then open http://localhost:5313
- Tests, in `projectnode/`: `npm test`. They need the database and replace its data with the sample data.
- After changing a SQL file: `docker compose down -v`, then start the database again

## Structure

- `DDL.sql`: creates `sp_load_musicdb`, which rebuilds the tables and sample data
- `PL.sql`: stored procedures for create, update and delete
- `DML.sql`: reference queries. The app does not run it.
- `projectnode/database/`: the database connection

## Code

- Change data through stored procedures, called with `?` placeholders.
- Money is `DECIMAL(10,2)` in tables and in procedure parameters.
- Procedures must not leave connection settings changed, because connections are reused.
- Pass row data to scripts with `data-` attributes, not inside `onclick`.
- Keep the source citations in the SQL and JavaScript files.

## Workflow

- The code branch is `master`. Never commit or push to it. `main` is an old README-only branch.
- Use a `feature/`, `fix/` or `docs/` branch and one small pull request per change.

## Security

This repository is public. Never commit passwords or `.env`. The app has no login, so run it on localhost only.
All customer and card data must be made up.
