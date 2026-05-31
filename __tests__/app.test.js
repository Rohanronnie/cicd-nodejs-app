const request = require('supertest');
const app = require('../app');

describe('API Endpoints', () => {

  // Test 1: Home route returns correct message
  test('GET / returns welcome message', async () => {
    const res = await request(app).get('/');
    expect(res.statusCode).toBe(200);
    expect(res.body.message).toBe('Hello from CI/CD Pipeline!');
  });

  // Test 2: Health route returns healthy status
  // This mirrors what Kubernetes checks in production
  test('GET /health returns healthy status', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('healthy');
  });

});