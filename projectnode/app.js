
// Express
const express = require('express');
const app = express();
app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static('public'));

const PORT = Number(process.env.PORT) || 5313;

// The app has no login, so anyone who can open it could wipe the data.
// The reset button works only when ALLOW_RESET=true is in .env.
const ALLOW_RESET = process.env.ALLOW_RESET === 'true';

// Database
const db = require('./database/db-connector');


// Handlebars
const { engine } = require('express-handlebars'); // Import express-handlebars engine
app.engine('.hbs', engine({ extname: '.hbs' })); // Create instance of handlebars
app.set('view engine', '.hbs'); // Use handlebars engine for *.hbs files.

// ########################################
// ########## ROUTE HANDLERS
// RESET THE DATABASE
app.post('/reset-database', async (req, res) => {
    if (!ALLOW_RESET) {
        return res.status(403).json({ error: 'Reset is turned off.' });
    }

    try {
        await db.query('CALL sp_load_musicdb();');
        res.status(200).json({ message: 'Database reset successfully.' });
    } catch (error) {
        console.error('Error resetting database:', error);
        res.status(500).json({ error: 'Failed to reset database.' });
    }
});

// DELETE ROUTES

// Citation for the following route:
// Date: 05/11/2025
// Adapted from:
// Source URL: https://canvas.oregonstate.edu/courses/1999601/pages/exploration-implementing-cud-operations-in-your-app?module_item_id=25352968
app.post('/Customers/delete', async function (req, res) {
    try {
        let data = req.body;

        const query1 = `CALL sp_DeleteCustomer(?);`;
        await db.query(query1, [data.delete_customer_id]);

        console.log(`DELETE Customer. ID: ${data.delete_customer_id} ` +
            `Name: ${data.delete_customer_name}`
        );

        res.redirect('/Customers');
    } catch (error) {
        console.error('Error executing queries:', error);
        res.status(500).send('An error occurred while executing the database queries.');
    }
});

app.post('/Employees/delete', async function (req, res) {
    try {
        let data = req.body;

        const query1 = `CALL sp_DeleteEmployee(?);`;
        await db.query(query1, [data.delete_employee_id]);

        console.log(`DELETE Employee. ID: ${data.delete_employee_id} ` +
            `Name: ${data.delete_employee_name}`
        );

        res.redirect('/Employees');
    } catch (error) {
        console.error('Error executing queries:', error);
        res.status(500).send('An error occurred while executing the database queries.');
    }
});


app.post('/Items/delete', async function (req, res) {
    try {
        let data = req.body;

        const query1 = `CALL sp_DeleteItem(?);`;
        await db.query(query1, [data.delete_item_id]);

        console.log(`DELETE Item. ID: ${data.delete_item_id} ` +
            `Name: ${data.delete_item_name}`
        );

        res.redirect('/Items');
    } catch (error) {
        console.error('Error executing queries:', error);
        res.status(500).send('An error occurred while executing the database queries.');
    }
});

app.post('/PurchaseItems/delete', async function (req, res) {
    try {
        let data = req.body;
        const query = `CALL sp_DeletePurchaseItem(?);`;
        await db.query(query, [data.delete_purchaseItem_id]); // <-- matches form field name
        console.log(`PurchaseItem deleted: ID ${data.delete_purchaseItem_id}`);
        res.redirect('/PurchaseItems');
    } catch (error) {
        console.error('Error deleting PurchaseItem:', error.sqlMessage || error.message);
        res.status(500).send('An error occurred while deleting the PurchaseItem.');
    }
});

// CREATE ROUTES

app.post('/Customers/create', async function (req, res) {
    try {
        let data = req.body;

        const query1 = `CALL sp_CreateCustomer(?, ?, ?, ?, @new_id);`;

        const [[[rows]]] = await db.query(query1, [
            data.create_customer_firstName,
            data.create_customer_lastName,
            data.create_customer_phoneNumber,
            data.create_customer_email,
        ]);

        console.log(`Customer created: ${data.create_customer_firstName} ${data.create_customer_lastName}`);
        res.redirect('/Customers');
    } catch (error) {
        console.error('Error creating customer:', error);
        res.status(500).send('An error occurred while creating the customer.');
    }
});

app.post('/PurchaseItems/create', async (req, res) => {
  try {
    const { purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice } = req.body;

    const [[[row]]] = await db.query(
      "CALL sp_CreatePurchaseItem(?, ?, ?, ?, ?, @newId);",
      [purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice]
    );
    console.log("New PurchaseItem ID:", row.new_id);

    res.redirect('/PurchaseItems');
  } catch (err) {
    console.error('Error creating PurchaseItem:', err);
    res.status(500).send("An error occurred while creating the PurchaseItem.");
  }
});

// UPDATE ROUTES

app.post('/Customers/update', async function (req, res) {
    try {
        const { customerId, firstName, lastName, phoneNumber, email } = req.body;
        await db.query('CALL sp_UpdateCustomer(?, ?, ?, ?, ?);',
            [customerId, firstName, lastName, phoneNumber, email]);
        res.redirect('/Customers');
    } catch (error) {
        console.error('Error updating customer:', error);
        res.status(500).send('An error occurred while updating the customer.');
    }
});

app.post('/Employees/update', async function (req, res) {
    try {
        const { employeeId, firstName, lastName, position } = req.body;
        await db.query('CALL sp_UpdateEmployee(?, ?, ?, ?);',
            [employeeId, firstName, lastName, position]);
        res.redirect('/Employees');
    } catch (error) {
        console.error('Error updating employee:', error);
        res.status(500).send('An error occurred while updating the employee.');
    }
});

app.post('/Items/update', async function (req, res) {
    try {
        const { itemId, itemTypeId, itemName, itemPrice } = req.body;
        await db.query('CALL sp_UpdateItem(?, ?, ?, ?);',
            [itemId, itemTypeId, itemName, itemPrice]);
        res.redirect('/Items');
    } catch (error) {
        console.error('Error updating item:', error);
        res.status(500).send('An error occurred while updating the item.');
    }
});

// UPDATE PurchaseItem
app.post('/PurchaseItems/update', async (req, res) => {
  try {
    const { purchaseItemId, purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice } = req.body;
    await db.query(
      "CALL sp_UpdatePurchaseItem(?, ?, ?, ?, ?, ?);",
      [purchaseItemId, purchaseId, itemId, itemQuantity, itemPrice, itemTotalPrice]
    );
    res.redirect('/PurchaseItems');
  } catch (err) {
    console.error('Error updating PurchaseItem:', err.sqlMessage || err.message || err);
    res.status(500).send("An error occurred while updating the PurchaseItem.");
  }
});

// READ ROUTES
app.get('/', async function (req, res) {
    try {
        res.render('home', { allowReset: ALLOW_RESET }); // Render the home.hbs file
    } catch (error) {
        console.error('Error rendering page:', error);
        // Send a generic error message to the browser
        res.status(500).send('An error occurred while rendering the page.');
    }
});



app.get('/Employees', async function (req, res) {
    try {
        // Create and execute our queries
        const query = 'SELECT * FROM Employees;';
        const [employee] = await db.query(query);

        // Render the bsg-people.hbs file, and also send the renderer
        //  an object that contains our bsg_people and bsg_homeworld information
        res.render('Employees', { employee: employee });
    } catch (error) {
        console.error('Error executing queries:', error);
        // Send a generic error message to the browser
        res.status(500).send(
            'An error occurred while executing the database queries.'
        );
    }
});

app.get('/Customers', async function (req, res) {
    try {
        // Create and execute our queries
        const query = 'SELECT * FROM Customers;';
        const [customer] = await db.query(query);

        // Render the bsg-people.hbs file, and also send the renderer
        //  an object that contains our bsg_people and bsg_homeworld information
        res.render('Customers', { customer: customer });
    } catch (error) {
        console.error('Error executing queries:', error);
        // Send a generic error message to the browser
        res.status(500).send(
            'An error occurred while executing the database queries.'
        );
    }
});

// Citation for the following get route:
// Date: 05/30/2025
// Copy from:
// Source URL: https://m365.cloud.microsoft/
// Prompt: modify this get route from Node.js app [Insert the get route here] to display the purchaseDate and the creditCardExp in year/month/day format instead of display detailed date like this [Mon Jan 20 2025 00:00:00 GMT-0800 (Pacific Standard Time)]
//        then, I asked to modify it without install moment.js 
app.get('/Purchases', async function (req, res) {
    try {
        // Only the last four card digits leave the database.
        const query = `SELECT purchaseId, customerId, employeeId, purchaseDate,
            CONCAT('**** ', RIGHT(creditCardNumb, 4)) AS creditCardNumb,
            creditCardExp, costOfSale, purchaseType FROM Purchases;`;
        const [purchases] = await db.query(query);

        // Format the dates using native JavaScript
        const formattedPurchases = purchases.map(purchase => {
            const formatDate = (date) => {
                const d = new Date(date);
                const year = d.getFullYear();
                const month = String(d.getMonth() + 1).padStart(2, '0');
                const day = String(d.getDate()).padStart(2, '0');
                return `${year}/${month}/${day}`;
            };

            return {
                ...purchase,
                purchaseDate: formatDate(purchase.purchaseDate),
                creditCardExp: formatDate(purchase.creditCardExp)
            };
        });

        res.render('Purchases', { purchase: formattedPurchases });
    } catch (error) {
        console.error('Error executing queries:', error);
        res.status(500).send(
            'An error occurred while executing the database queries.'
        );
    }
});

app.get('/ItemTypes', async function (req, res) {
    try {
        // Create and execute our queries
        const query = 'SELECT * FROM ItemTypes;';
        const [itemType] = await db.query(query);

        // Render the bsg-people.hbs file, and also send the renderer
        //  an object that contains our bsg_people and bsg_homeworld information
        res.render('ItemTypes', { itemType: itemType });
    } catch (error) {
        console.error('Error executing queries:', error);
        // Send a generic error message to the browser
        res.status(500).send(
            'An error occurred while executing the database queries.'
        );
    }
});

app.get('/Items', async function (req, res) {
    try {
        // Create and execute our queries
        const query = 'SELECT * FROM Items;';
        const [item] = await db.query(query);

        // Render the bsg-people.hbs file, and also send the renderer
        //  an object that contains our bsg_people and bsg_homeworld information
        res.render('Items', { item: item });
    } catch (error) {
        console.error('Error executing queries:', error);
        // Send a generic error message to the browser
        res.status(500).send(
            'An error occurred while executing the database queries.'
        );
    }
});

app.get('/PurchaseItems', async function (req, res) {
    try {
        // Create and execute our queries
        const query = 'SELECT * FROM PurchaseItems;';
        const [purchaseItem] = await db.query(query);

        // Render the bsg-people.hbs file, and also send the renderer
        //  an object that contains our bsg_people and bsg_homeworld information
        res.render('PurchaseItems', { purchaseItem: purchaseItem });
    } catch (error) {
        console.error('Error executing queries:', error);
        // Send a generic error message to the browser
        res.status(500).send(
            'An error occurred while executing the database queries.'
        );
    }
});



// ########################################
// ########## LISTENER

app.listen(PORT, '127.0.0.1', function () {
    console.log(
        'Express started on http://localhost:' +
            PORT +
            '; press Ctrl-C to terminate.'
    );
});
