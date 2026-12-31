// Runs the real app against the database in .env.
// Each test starts by loading the sample data again, which removes any other data.
const { test, before, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const path = require('node:path');
const db = require('../database/db-connector');

const PORT = 5399;
const URL = `http://127.0.0.1:${PORT}`;
let app;

function post(route, fields) {
    return fetch(URL + route, {
        method: 'POST',
        body: new URLSearchParams(fields),
        redirect: 'manual'
    });
}

async function getRow(sql, values) {
    const [rows] = await db.query(sql, values);
    return rows[0];
}

before(async () => {
    app = spawn(process.execPath, ['app.js'], {
        cwd: path.join(__dirname, '..'),
        env: { ...process.env, PORT, ALLOW_RESET: 'true' },
        stdio: ['ignore', 'pipe', 'inherit']
    });
    await new Promise((resolve, reject) => {
        app.stdout.on('data', text => String(text).includes('Express started') && resolve());
        app.once('exit', () => reject(new Error('The app did not start.')));
    });
});

beforeEach(() => db.query('CALL sp_load_musicdb();'));

after(async () => {
    app.kill();
    await db.end();
});

test('every page opens', async () => {
    for (const page of ['/', '/Employees', '/Customers', '/Purchases', '/ItemTypes', '/Items', '/PurchaseItems']) {
        const response = await fetch(URL + page);
        assert.equal(response.status, 200, page);
    }
});

test('edits to customers, employees and items are saved', async () => {
    await post('/Customers/update', { customerId: 1, firstName: 'Ada', lastName: 'Smith', phoneNumber: '1', email: 'a@example.com' });
    await post('/Employees/update', { employeeId: 2, firstName: 'Kim', lastName: 'Join', position: 'manager' });
    await post('/Items/update', { itemId: 4, itemTypeId: 2, itemName: 'Snare Drums', itemPrice: '499.99' });

    assert.equal((await getRow('SELECT firstName FROM Customers WHERE customerId = 1')).firstName, 'Ada');
    assert.equal((await getRow('SELECT position FROM Employees WHERE employeeId = 2')).position, 'manager');
    assert.equal((await getRow('SELECT itemPrice FROM Items WHERE itemId = 4')).itemPrice, '499.99');
});

test('purchase item prices keep their cents', async () => {
    await post('/PurchaseItems/create', { purchaseId: 1, itemId: 1, itemQuantity: 1, itemPrice: '19.99', itemTotalPrice: '19.99' });

    const row = await getRow('SELECT itemPrice, itemTotalPrice FROM PurchaseItems ORDER BY purchaseItemId DESC LIMIT 1');
    assert.deepEqual({ ...row }, { itemPrice: '19.99', itemTotalPrice: '19.99' });
});

test('an item that was never sold can be deleted', async () => {
    const [{ insertId }] = await db.query("INSERT INTO Items (itemTypeId, itemName, itemPrice) VALUES (1, 'Ukulele', 80)");

    const response = await post('/Items/delete', { delete_item_id: insertId });
    assert.equal(response.status, 302);
    assert.equal(await getRow('SELECT itemId FROM Items WHERE itemId = ?', [insertId]), undefined);
});

test('a customer added after a reset is saved', async () => {
    assert.equal((await post('/reset-database', {})).status, 200);
    await post('/Customers/create', {
        create_customer_firstName: 'New', create_customer_lastName: 'Person',
        create_customer_phoneNumber: '1', create_customer_email: ''
    });

    // This query uses a different connection from the app's.
    assert.ok(await getRow("SELECT customerId FROM Customers WHERE firstName = 'New'"));
});

test('full card numbers are not sent to the browser', async () => {
    const page = await (await fetch(`${URL}/Purchases`)).text();
    assert.ok(page.includes('**** 3210'));
    assert.ok(!page.includes('9876543210'));
});
