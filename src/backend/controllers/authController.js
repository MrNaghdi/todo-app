const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { createUser, findUserByEmail } = require('../models/userModel');

const register = async (req, res) => {
    const { firstname, lastname, email, password } = req.body;
    try {
        await createUser(firstname, lastname, email, password);
        res.status(201).json({ message: 'User created' });
    } catch (err) {
        res.status(400).json({ error: 'Email already exists' });
    }
};

const login = async (req, res) => {
    const { email, password } = req.body;
    const user = await findUserByEmail(email);
    if (!user) return res.status(401).json({ error: 'Invalid credentials' });

    const valid = await bcrypt.compare(password, user.password);
    if (!valid) return res.status(401).json({ error: 'Invalid credentials' });

    const token = jwt.sign({ id: user.id, email }, process.env.JWT_SECRET);
    res.json({ token });
};

module.exports = { register, login };