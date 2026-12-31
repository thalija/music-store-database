# Music Store Database

**Overview**<br>
T18 Sound is a retail store that has 200 employees and they sell $5 million annually in musical instruments, audio equipment, accessories, and instructional material. 
Items for sale are conducted both through a physical storefront and an online e-commerce platform. Employees generate sales and earn commissions based on individual and quarterly sales performance. Purchases, sales forecasting, and performance bonuses are all driven by data from a centralized database system.

**A database-driven website requested by T18 Sound store to record:**<br>
**Customers** – including prospective customers and those who’ve made purchases<br>
**Purchases** – record of individual transactions<br>
**PurchaseItems** – line items within each purchase and track the item quantity<br>
**Items** – the musical products and accessories for sale<br>
**ItemTypes** — define categories of items sold<br>
**Employees** – retail staff who assist customers and process sales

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

## Entity Relationship Diagram

![Entity Relationship Diagram](Entity%20Relationship%20Diagram.png)



## Schema

![Schema](Schema.png)


