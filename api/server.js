const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;
const ENV_NAME = process.env.APP_ENV || 'staging';

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy', service: 'api', env: ENV_NAME });
});

app.get('/api/message', (req, res) => {
  res.json({
    message: 'Hello from Microservices API!',
    environment: ENV_NAME,
    version: 'v1.0'
  });
});

app.listen(PORT, '0.0.0.0', () => console.log(`API running on port ${PORT}`));
