// routes/cart.js — Full CRUD for cart items
const router = require('express').Router();
const db     = require('../config/db');
const authMw = require('../middleware/auth');

// Ensure the user has a cart row, returns cart.id
async function ensureCart(userId) {
  const [rows] = await db.query('SELECT id FROM cart WHERE user_id=?', [userId]);
  if (rows.length) return rows[0].id;
  const [res] = await db.query('INSERT INTO cart (user_id) VALUES (?)', [userId]);
  return res.insertId;
}

// GET — full cart with items
router.get('/', authMw, async (req, res) => {
  try {
    const cartId = await ensureCart(req.userId);
    const [items] = await db.query(
      `SELECT ci.id, ci.cart_id, ci.food_item_id, ci.quantity, ci.special_instructions,
              f.name, f.price, f.image, f.description, c.name AS category_name,
              (ci.quantity * f.price) AS line_total
       FROM cart_items ci
       JOIN food_items f ON f.id = ci.food_item_id
       JOIN categories c ON c.id = f.category_id
       WHERE ci.cart_id = ?`,
      [cartId]
    );
    const subtotal     = items.reduce((sum, i) => sum + parseFloat(i.line_total), 0);
    const delivery_fee = items.length ? 2.99 : 0;
    const total        = subtotal + delivery_fee;
    res.json({ success: true, cart_id: cartId, items, subtotal, delivery_fee, total });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST — add item to cart
router.post('/add', authMw, async (req, res) => {
  try {
    const { food_item_id, quantity = 1, special_instructions } = req.body;
    if (!food_item_id) return res.status(400).json({ success: false, message: 'food_item_id required' });

    const cartId = await ensureCart(req.userId);

    // Check if item already in cart — if so, increment
    const [existing] = await db.query(
      'SELECT id, quantity FROM cart_items WHERE cart_id=? AND food_item_id=?',
      [cartId, food_item_id]
    );

    if (existing.length) {
      const newQty = existing[0].quantity + parseInt(quantity);
      await db.query('UPDATE cart_items SET quantity=?, special_instructions=? WHERE id=?',
        [newQty, special_instructions || null, existing[0].id]);
    } else {
      await db.query(
        'INSERT INTO cart_items (cart_id, food_item_id, quantity, special_instructions) VALUES (?,?,?,?)',
        [cartId, food_item_id, quantity, special_instructions || null]
      );
    }

    // Return fresh cart
    const [items] = await db.query(
      `SELECT ci.id, ci.food_item_id, ci.quantity, ci.special_instructions,
              f.name, f.price, f.image, (ci.quantity * f.price) AS line_total
       FROM cart_items ci JOIN food_items f ON f.id=ci.food_item_id WHERE ci.cart_id=?`,
      [cartId]
    );
    const subtotal = items.reduce((s, i) => s + parseFloat(i.line_total), 0);
    res.json({ success: true, message: 'Item added to cart', items, subtotal, delivery_fee: 2.99, total: subtotal + 2.99 });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// PUT — update quantity
router.put('/item/:cartItemId', authMw, async (req, res) => {
  try {
    const { quantity, special_instructions } = req.body;
    if (!quantity || quantity < 1)
      return res.status(400).json({ success: false, message: 'Quantity must be >= 1' });

    // Verify ownership
    const cartId = await ensureCart(req.userId);
    const [ci] = await db.query('SELECT id FROM cart_items WHERE id=? AND cart_id=?', [req.params.cartItemId, cartId]);
    if (!ci.length) return res.status(404).json({ success: false, message: 'Cart item not found' });

    await db.query('UPDATE cart_items SET quantity=?, special_instructions=? WHERE id=?',
      [quantity, special_instructions || null, req.params.cartItemId]);

    const [items] = await db.query(
      `SELECT ci.id, ci.food_item_id, ci.quantity, f.name, f.price, f.image,
              (ci.quantity*f.price) AS line_total
       FROM cart_items ci JOIN food_items f ON f.id=ci.food_item_id WHERE ci.cart_id=?`,
      [cartId]
    );
    const subtotal = items.reduce((s, i) => s + parseFloat(i.line_total), 0);
    res.json({ success: true, message: 'Cart updated', items, subtotal, delivery_fee: 2.99, total: subtotal + 2.99 });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// DELETE — remove single item
router.delete('/item/:cartItemId', authMw, async (req, res) => {
  try {
    const cartId = await ensureCart(req.userId);
    const [ci] = await db.query('SELECT id FROM cart_items WHERE id=? AND cart_id=?', [req.params.cartItemId, cartId]);
    if (!ci.length) return res.status(404).json({ success: false, message: 'Cart item not found' });

    await db.query('DELETE FROM cart_items WHERE id=?', [req.params.cartItemId]);

    const [items] = await db.query(
      `SELECT ci.id, ci.food_item_id, ci.quantity, f.name, f.price, f.image,
              (ci.quantity*f.price) AS line_total
       FROM cart_items ci JOIN food_items f ON f.id=ci.food_item_id WHERE ci.cart_id=?`,
      [cartId]
    );
    const subtotal = items.reduce((s, i) => s + parseFloat(i.line_total), 0);
    const delivery_fee = items.length ? 2.99 : 0;
    res.json({ success: true, message: 'Item removed', items, subtotal, delivery_fee, total: subtotal + delivery_fee });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// DELETE — clear entire cart
router.delete('/clear', authMw, async (req, res) => {
  try {
    const cartId = await ensureCart(req.userId);
    await db.query('DELETE FROM cart_items WHERE cart_id=?', [cartId]);
    res.json({ success: true, message: 'Cart cleared', items: [], subtotal: 0, delivery_fee: 0, total: 0 });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
