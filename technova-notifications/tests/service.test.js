const notificationService = require('../src/services/notificationService');

describe('notificationService', () => {
  beforeEach(() => {
    notificationService.clear();
  });

  it('cria notificação com id, status sent e data', () => {
    const n = notificationService.create({
      orderId: 'order-010',
      customerEmail: 'cliente@email.com',
      type: 'order_created',
      message: 'Pedido criado'
    });
    expect(n.id).toMatch(/^notif-/);
    expect(n.status).toBe('sent');
    expect(n.createdAt).toBeDefined();
  });

  it('getAll retorna cópia da lista', () => {
    notificationService.create({ orderId: 'a', customerEmail: 'x@x.com', type: 't', message: 'm' });
    const lista = notificationService.getAll();
    lista.push({});
    expect(notificationService.getAll()).toHaveLength(1);
  });

  it('getByOrderId filtra pelo pedido', () => {
    notificationService.create({ orderId: 'a', customerEmail: 'x@x.com', type: 't', message: 'm' });
    notificationService.create({ orderId: 'b', customerEmail: 'x@x.com', type: 't', message: 'm' });
    expect(notificationService.getByOrderId('a')).toHaveLength(1);
    expect(notificationService.getByOrderId('c')).toHaveLength(0);
  });

  it('clear esvazia a lista', () => {
    notificationService.create({ orderId: 'a', customerEmail: 'x@x.com', type: 't', message: 'm' });
    notificationService.clear();
    expect(notificationService.getAll()).toHaveLength(0);
  });
});
