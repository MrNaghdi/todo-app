#!/bin/bash
# Application Server (app01) - Backend API

echo "=== Setting up Application Server (app01) ==="

# Update packages
sudo apt update -y

# Install Node.js and npm
sudo apt install -y nodejs npm

# Create backend directory
mkdir -p /home/vagrant/backend
cd /home/vagrant/backend

# Copy backend files or create them
if [ -d /vagrant/src/backend ]; then
    echo "Copying backend files from /vagrant/src/backend"
    cp -r /vagrant/src/backend/* .
else
    echo "Creating backend files from scratch"
    
    # Create package.json
    cat > package.json <<'EOF'
{
  "name": "todo-backend",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.2",
    "pg": "^8.10.0",
    "jsonwebtoken": "^9.0.0",
    "bcrypt": "^5.1.0",
    "cors": "^2.8.5",
    "dotenv": "^16.0.3"
  }
}
EOF

    # Create .env file
    cat > .env <<'EOF'
DB_USER=admin
DB_HOST=192.168.56.13
DB_NAME=todo_app
DB_PASSWORD=admin123
DB_PORT=5432
JWT_SECRET=my_super_secret_key_change_in_production
PORT=3000
EOF

    # Create server.js
    cat > server.js <<'EOF'
const express = require('express');
const { Pool } = require('pg');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcrypt');
const cors = require('cors');
require('dotenv').config();

const app = express();
app.use(cors());
app.use(express.json());

const pool = new Pool({
    user: process.env.DB_USER || 'admin',
    host: process.env.DB_HOST || '192.168.56.13',
    database: process.env.DB_NAME || 'todo_app',
    password: process.env.DB_PASSWORD || 'admin123',
    port: process.env.DB_PORT || 5432,
});

const SECRET_KEY = process.env.JWT_SECRET || 'my_secret_key';

// Health check
app.get('/health', (req, res) => {
    res.json({ status: 'ok', service: 'backend' });
});

// Register
app.post('/auth/register', async (req, res) => {
    const { firstname, lastname, email, password } = req.body;
    try {
        const hashed = await bcrypt.hash(password, 10);
        await pool.query(
            'INSERT INTO users (firstname, lastname, email, password) VALUES ($1, $2, $3, $4)',
            [firstname, lastname, email, hashed]
        );
        res.status(201).json({ message: 'User created successfully' });
    } catch (err) {
        res.status(400).json({ error: 'Email already exists' });
    }
});

// Login
app.post('/auth/login', async (req, res) => {
    const { email, password } = req.body;
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    if (result.rows.length === 0) {
        return res.status(401).json({ error: 'Invalid credentials' });
    }

    const user = result.rows[0];
    const valid = await bcrypt.compare(password, user.password);
    if (!valid) {
        return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = jwt.sign({ id: user.id, email }, SECRET_KEY);
    res.json({ token });
});

// Auth middleware
const authMiddleware = (req, res, next) => {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) {
        return res.status(401).json({ error: 'No token provided' });
    }
    try {
        const decoded = jwt.verify(token, SECRET_KEY);
        req.user = decoded;
        next();
    } catch (err) {
        res.status(401).json({ error: 'Invalid token' });
    }
};

// Get all todos for user
app.get('/todos', authMiddleware, async (req, res) => {
    const result = await pool.query(
        'SELECT * FROM todos WHERE user_id = $1 ORDER BY id DESC',
        [req.user.id]
    );
    res.json(result.rows);
});

// Create new todo
app.post('/todos', authMiddleware, async (req, res) => {
    const { task } = req.body;
    if (!task) {
        return res.status(400).json({ error: 'Task is required' });
    }
    const result = await pool.query(
        'INSERT INTO todos (task, user_id) VALUES ($1, $2) RETURNING *',
        [task, req.user.id]
    );
    res.status(201).json(result.rows[0]);
});

// Update todo status (complete/uncomplete)
app.patch('/todos/:id', authMiddleware, async (req, res) => {
    const { id } = req.params;
    const { completed } = req.body;
    if (typeof completed !== 'boolean') {
        return res.status(400).json({ error: 'completed must be boolean' });
    }
    const result = await pool.query(
        'UPDATE todos SET completed = $1 WHERE id = $2 AND user_id = $3 RETURNING *',
        [completed, id, req.user.id]
    );
    if (result.rows.length === 0) {
        return res.status(404).json({ error: 'Todo not found' });
    }
    res.json(result.rows[0]);
});

// Delete todo
app.delete('/todos/:id', authMiddleware, async (req, res) => {
    const { id } = req.params;
    await pool.query(
        'DELETE FROM todos WHERE id = $1 AND user_id = $2',
        [id, req.user.id]
    );
    res.status(204).send();
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Backend running on port ${PORT}`);
});
EOF
fi

# Install dependencies
npm install

# Start backend as a service
sudo tee /etc/systemd/system/todo-backend.service > /dev/null <<EOF
[Unit]
Description=Todo App Backend
After=network.target

[Service]
User=vagrant
WorkingDirectory=/home/vagrant/backend
ExecStart=/usr/bin/node /home/vagrant/backend/server.js
Restart=always
RestartSec=10
Environment=NODE_ENV=production

[Install]
WantedBy=multi-user.target
EOF

# Enable and start service
sudo systemctl daemon-reload
sudo systemctl enable todo-backend
sudo systemctl start todo-backend

# Check status
sudo systemctl status todo-backend --no-pager

echo "=== Application Server setup complete ==="