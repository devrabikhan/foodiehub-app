// routes/categories.js
const router = require('express').Router();
const db     = require('../config/db');
const authMw = require('../middleware/auth');

router.get('/', async (req, res) => {
  try {
    const [rows] = await db.query('SELECT * FROM categories WHERE is_active=1 ORDER BY name');
    res.json({ success: true, categories: rows });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

router.get('/:id/items', async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT * FROM food_items WHERE category_id=? AND is_available=1 ORDER BY name',
      [req.params.id]
    );
    res.json({ success: true, items: rows });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
