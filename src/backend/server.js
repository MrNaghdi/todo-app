require('dotenv').config();
const app = require('./app');
const pool = require('./db/pool');

const PORT = process.env.PORT || 3000;
//connect to database
pool.connect()
    .then(() => console.log('✅ Connected to database'))
    .catch(err => console.error('❌ Database connection failed:', err.message));

app.listen(PORT, () => console.log(`🚀 Server running on port ${PORT}`));