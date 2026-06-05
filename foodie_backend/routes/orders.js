// routes/orders.js
const router = require('express').Router();
const db     = require('../config/db');
const authMw = require('../middleware/auth');

// POST — checkout: create order from current cart
router.post('/checkout', authMw, async (req, res) => {
  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();

    const { delivery_address, payment_method = 'cash', notes } = req.body;
    if (!delivery_address)
      return res.status(400).json({ success: false, message: 'delivery_address required' });

    // Get cart
    const [cartRows] = await conn.query('SELECT id FROM cart WHERE user_id=?', [req.userId]);
    if (!cartRows.length) return res.status(400).json({ success: false, message: 'Cart is empty' });
    const cartId = cartRows[0].id;

    const [items] = await conn.query(
      `SELECT ci.food_item_id, ci.quantity, ci.special_instructions, f.price
       FROM cart_items ci JOIN food_items f ON f.id=ci.food_item_id WHERE ci.cart_id=?`,
      [cartId]
    );
    if (!items.length) return res.status(400).json({ success: false, message: 'Cart is empty' });

    const subtotal     = items.reduce((s, i) => s + i.quantity * parseFloat(i.price), 0);
    const delivery_fee = 2.99;
    const total_amount = subtotal + delivery_fee;

    // Create order
    const [orderResult] = await conn.query(
      `INSERT INTO orders (user_id, total_amount, delivery_fee, delivery_address, payment_method, notes)
       VALUES (?,?,?,?,?,?)`,
      [req.userId, total_amount, delivery_fee, delivery_address, payment_method, notes || null]
    );
    const orderId = orderResult.insertId;

    // Insert order items
    for (const item of items) {
      await conn.query(
        'INSERT INTO order_items (order_id, food_item_id, quantity, unit_price, special_instructions) VALUES (?,?,?,?,?)',
        [orderId, item.food_item_id, item.quantity, item.price, item.special_instructions]
      );
    }

    // Clear cart
    await conn.query('DELETE FROM cart_items WHERE cart_id=?', [cartId]);

    await conn.commit();
    res.status(201).json({
      success: true,
      message: 'Order placed successfully',
      order: { id: orderId, total_amount, delivery_fee, status: 'pending', payment_method }
    });
  } catch (err) {
    await conn.rollback();
    res.status(500).json({ success: false, message: err.message });
  } finally {
    conn.release();
  }
});

// GET — order history
router.get('/', authMw, async (req, res) => {
  try {
    const [orders] = await db.query(
      'SELECT * FROM orders WHERE user_id=? ORDER BY created_at DESC',
      [req.userId]
    );
    for (const order of orders) {
      const [items] = await db.query(
        `SELECT oi.*, f.name, f.image FROM order_items oi JOIN food_items f ON f.id=oi.food_item_id WHERE oi.order_id=?`,
        [order.id]
      );
      order.items = items;
    }
    res.json({ success: true, orders });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// GET — single order
router.get('/:id', authMw, async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM orders WHERE id=? AND user_id=?', [req.params.id, req.userId]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'Order not found' });
    const [items] = await db.query(
      `SELECT oi.*, f.name, f.image FROM order_items oi JOIN food_items f ON f.id=oi.food_item_id WHERE oi.order_id=?`,
      [rows[0].id]
    );
    rows[0].items = items;
    res.json({ success: true, order: rows[0] });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;


// ══════════════════════════════════════════════════════════════
// routes/favourites.js  (exported separately but kept in same file for brevity)
// Re-export via server.js using separate require
// ══════════════════════════════════════════════════════════════
