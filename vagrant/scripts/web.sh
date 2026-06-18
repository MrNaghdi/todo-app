#!/bin/bash
# Web Server (web01) - Frontend

echo "=== Setting up Web Server (web01) ==="

# Update packages
sudo apt update -y

# Install Nginx
sudo apt install -y nginx

# Copy frontend files or create placeholder
if [ -d /vagrant/src/frontend ]; then
    sudo cp -r /vagrant/src/frontend/* /var/www/html/
    echo "Frontend files copied from /vagrant/src/frontend"
else
    # Create a placeholder page
    sudo tee /var/www/html/index.html > /dev/null <<'EOF'
<!DOCTYPE html>
<html>
<head><title>Todo App - Frontend</title></head>
<body>
    <h1>Todo App Frontend</h1>
    <p>Frontend server is running on web01</p>
    <p>Please ensure backend is running on app01:3000</p>
</body>
</html>
EOF
    echo "Placeholder frontend created"
fi

# Restart Nginx
sudo systemctl restart nginx

echo "=== Web Server setup complete ==="