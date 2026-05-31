const express = require('express');
const app = express();

// Main route — returns app info as JSON
app.get('/', (req, res) => {
  res.json({
    message: 'Hello from CI/CD Pipeline!',
    version: '1.0.0',
    environment: process.env.NODE_ENV || 'development'
  });
});

// Health check route — Kubernetes uses this
// to know if the container is running correctly
app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy' });
});

const PORT = process.env.PORT || 3000;

// Only start the server when running app.js directly
// When tests import this file, the server does NOT start
// This prevents port conflicts during testing
if (require.main === module) {
  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
  });
}

// Export the app so test files can import it
module.exports = app;