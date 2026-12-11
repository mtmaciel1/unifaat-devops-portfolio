const express = require('express');
const axios = require('axios');

const router = express.Router();

const NOTIFICATIONS_URL = process.env.NOTIFICATIONS_URL || 'http://localhost:3001';

// Ao criar um pedido, dispara notificação para o technova-notifications
router.post('/', async (req, res) => {
  const { product, quantity, customerEmail } = req.body;

  if (!product || !quantity) {
    return res.status(400).json({ error: 'Product and quantity are required' });
  }

  const order = {
    id: `order-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`,
    product,
    quantity,
    customerEmail,
    status: 'created',
    createdAt: new Date().toISOString()
  };

  try {
    await axios.post(`${NOTIFICATIONS_URL}/notifications/send`, {
      orderId: order.id,
      customerEmail: customerEmail || 'cliente@technova.com',
      type: 'order_created',
      message: `Pedido ${order.id} criado: ${quantity}x ${product}`
    }, { timeout: 3000 });
    order.notificationSent = true;
    console.log(`[ORDER] Notificação enviada para pedido ${order.id}`);
  } catch (error) {
    // Não falha o pedido por causa da notificação (resiliência)
    order.notificationSent = false;
    console.error(`[ORDER] Falha ao enviar notificação: ${error.message}`);
  }

  order.notification = { sent: order.notificationSent };
  res.status(201).json(order);
});

module.exports = router;
