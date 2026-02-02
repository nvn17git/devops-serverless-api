const express = require('express');
const { Pool } = require('pg');

const app = express();
const port = process.env.PORT || 80;

// Database connection config
const pool = new Pool({
  user: process.env.DB_USER || 'postgres',
  host: process.env.DB_HOST || 'localhost',
  database: process.env.DB_NAME || 'devopsdemo',
  password: process.env.DB_PASSWORD || 'Password123!',
  port: process.env.DB_PORT || 5432,
});

app.get('/', async (req, res) => {
  try {
    const result = await pool.query('SELECT NOW()');
    res.json({
      status: 'success',
      message: 'DevOps Serverless API',
      database_time: result.rows[0].now,
      environment: process.env.NODE_ENV || 'development'
    });
  } catch (err) {
    res.status(500).json({ status: 'error', message: err.message });
  }
});

app.get('/health', (req, res) => {
  res.status(200).send('OK');
});

if (require.main === module) {
  app.listen(port, () => {
    console.log(`DevOps Serverless API listening on port ${port}`);
  });
}

module.exports = app;
