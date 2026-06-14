const pool = require('../db/pool');
const bcrypt = require('bcrypt');

const createUser = async (firstname, lastname, email, password) => {
    const hashed = await bcrypt.hash(password, 10);
    const result = await pool.query(
        'INSERT INTO users (firstname, lastname, email, password) VALUES ($1, $2, $3, $4) RETURNING id',
        [firstname, lastname, email, hashed]
    );
    return result.rows[0];
};

const findUserByEmail = async (email) => {
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    return result.rows[0];
};

module.exports = { createUser, findUserByEmail };