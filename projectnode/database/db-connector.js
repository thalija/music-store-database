// Get an instance of mysql we can use in the app
let mysql = require('mysql2')

const { DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME } = process.env;

if (!DB_HOST || !DB_USER || !DB_PASSWORD || !DB_NAME) {
    throw new Error('Database settings are missing. Copy .env.example to .env.');
}

// Create a 'connection pool' using the provided credentials
const pool = mysql.createPool({
    waitForConnections: true,
    connectionLimit   : 10,
    host              : DB_HOST,
    port              : Number(DB_PORT) || 3306,
    user              : DB_USER,
    password          : DB_PASSWORD,
    database          : DB_NAME,

}).promise(); // This makes it so we can use async / await rather than callbacks

// Export it for use in our application
module.exports = pool;