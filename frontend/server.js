const express = require('express');
const app = express();
const PORT = process.env.PORT || 80;
const API_URL = process.env.API_URL || 'http://localhost:3000';
const ENV_NAME = process.env.APP_ENV || 'staging';

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy', service: 'frontend', env: ENV_NAME });
});

app.get('/', async (req, res) => {
  try {
    const response = await fetch(`${API_URL}/api/message`);
    const data = await response.json();
    res.send(`
      <h1>Microservices Capstone (${ENV_NAME})</h1>
      <p><strong>API Response:</strong> ${data.message}</p>
      <p><strong>Version:</strong> ${data.version}</p>
    `);
  } catch (err) {
    res.status(500).send(`<h1>Frontend Running (${ENV_NAME})</h1><p>API Error: ${err.message}</p>`);
  }
});

app.listen(PORT, '0.0.0.0', () => console.log(`Frontend running on port ${PORT}`));
