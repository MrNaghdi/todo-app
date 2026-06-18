#!/bin/bash
# Database Server (db01) - PostgreSQL

echo "=== Setting up Database Server (db01) ==="

# Update packages
sudo apt update -y

# Install PostgreSQL
sudo apt install -y postgresql postgresql-contrib

# Create database and user
sudo -u postgres psql <<'EOF'
CREATE USER admin WITH PASSWORD 'admin123';
CREATE DATABASE todo_app OWNER admin;
GRANT ALL PRIVILEGES ON DATABASE todo_app TO admin;
EOF

# Create tables
sudo -u postgres psql -d todo_app <<'EOF'
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    firstname VARCHAR(50) NOT NULL,
    lastname VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(100) NOT NULL
);

CREATE TABLE IF NOT EXISTS todos (
    id SERIAL PRIMARY KEY,
    task TEXT NOT NULL,
    completed BOOLEAN DEFAULT FALSE,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE
);
EOF

# Configure PostgreSQL to listen on all interfaces
sudo sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/g" /etc/postgresql/*/main/postgresql.conf

# Allow connections from any IP
echo "host    all             all             0.0.0.0/0               md5" | sudo tee -a /etc/postgresql/*/main/pg_hba.conf

# Restart PostgreSQL
sudo systemctl restart postgresql

# Check status
sudo systemctl status postgresql --no-pager

echo "=== Database Server setup complete ==="