const request = require('supertest');
const app = require('../app');

// Mock PG Pool for tests
jest.mock('pg', () => {
    const mPool = {
        query: jest.fn().mockResolvedValue({ rows: [{ now: '2023-01-01' }] }),
        end: jest.fn(),
    };
    return { Pool: jest.fn(() => mPool) };
});

describe('GET /', () => {
    it('should return 200 and success status', async () => {
        const res = await request(app).get('/');
        expect(res.statusCode).toEqual(200);
        expect(res.body.status).toEqual('success');
    });
});

describe('GET /health', () => {
    it('should return 200 OK', async () => {
        const res = await request(app).get('/health');
        expect(res.statusCode).toEqual(200);
        expect(res.text).toEqual('OK');
    });
});
