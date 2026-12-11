const request = require('supertest');
const axios = require('axios');
const app = require('../server');

jest.mock('axios');

describe('POST /orders (integração com notificações)', () => {
  afterEach(() => {
    jest.resetAllMocks();
  });

  it('cria pedido e marca notificação como enviada', async () => {
    axios.post.mockResolvedValue({ status: 201 });

    const res = await request(app)
      .post('/orders')
      .send({ product: 'Notebook', quantity: 1, customerEmail: 'teste@email.com' });

    expect(res.statusCode).toBe(201);
    expect(res.body.notificationSent).toBe(true);
    expect(res.body.notification.sent).toBe(true);
    expect(axios.post).toHaveBeenCalledWith(
      expect.stringContaining('/notifications/send'),
      expect.objectContaining({ orderId: res.body.id, type: 'order_created' }),
      expect.any(Object)
    );
  });

  it('cria pedido mesmo se o serviço de notificações estiver fora', async () => {
    axios.post.mockRejectedValue(new Error('connect ECONNREFUSED'));

    const res = await request(app)
      .post('/orders')
      .send({ product: 'Monitor', quantity: 2 });

    expect(res.statusCode).toBe(201);
    expect(res.body.notificationSent).toBe(false);
    expect(res.body.notification.sent).toBe(false);
  });

  it('retorna 400 sem campos obrigatórios', async () => {
    const res = await request(app).post('/orders').send({});
    expect(res.statusCode).toBe(400);
  });
});
