# Music Store Database

A web app for managing a music store's customers, employees, items and purchases. I built it for a databases course at Oregon State University.

![The Items page with the edit form open](docs/items.png)

T18 Sound is a made-up store that sells instruments and audio equipment in person and online. The app records who bought what, who sold it, and at what price.

Built with MariaDB, Node.js, Express and Handlebars.

## What it does

- Lists customers, employees, items, item types, purchases and purchase items
- Adds, edits and deletes customers and purchase items
- Edits and deletes employees and items
- Changes data through stored procedures in `PL.sql`
- Resets to the sample data with one button

## Run it

You need Docker and Node.js 22.9 or later.

```bash
git clone https://github.com/thalija/music-store-database.git
cd music-store-database
docker compose up -d --wait
cd projectnode
cp .env.example .env
npm install
npm start
```

Open http://localhost:5313. The database starts with made-up sample data.

The app has no login, so it accepts connections only from your own computer. To hide the RESET button, set `ALLOW_RESET=false` in `projectnode/.env`.

To delete the database and start again, run `docker compose down -v`. Do this after an update that changes a SQL file.

## Test it

With the database running:

```bash
cd projectnode
npm test
```

The tests load the sample data again, so any data you added is removed. GitHub also runs them on every pull request.

## How it fits together

| Path | What it holds |
|---|---|
| `DDL.sql` | The tables and sample data, inside the `sp_load_musicdb` procedure |
| `PL.sql` | Procedures that create, update and delete records |
| `DML.sql` | Reference queries |
| `projectnode/` | The web app and its tests |

## Entity Relationship Diagram

![Entity Relationship Diagram](Entity%20Relationship%20Diagram.png)



## Schema

![Schema](Schema.png)

The diagram shows an earlier version. `itemPrice` and `itemTotalPrice` in PurchaseItems are now `DECIMAL(10,2)`, so prices keep their cents.
