// routes/food.js
const router = require('express').Router();
const db     = require('../config/db');

// All food items with optional category filter and search
router.get('/', async (req, res) => {
  try {
    const { category_id, search, featured } = req.query;
    let sql    = `SELECT f.*, c.name AS category_name
                  FROM food_items f
                  JOIN categories c ON c.id = f.category_id
                  WHERE f.is_available = 1`;
    const params = [];

    if (category_id) { sql += ' AND f.category_id = ?'; params.push(category_id); }
    if (featured)    { sql += ' AND f.is_featured = 1'; }
    if (search)      { sql += ' AND f.name LIKE ?';     params.push(`%${search}%`); }

    sql += ' ORDER BY f.is_featured DESC, f.rating DESC';

    const [rows] = await db.query(sql, params);
    res.json({ success: true, items: rows });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// Single food item
router.get('/:id', async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT f.*, c.name AS category_name
       FROM food_items f JOIN categories c ON c.id=f.category_id
       WHERE f.id=?`,
      [req.params.id]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'Item not found' });
    res.json({ success: true, item: rows[0] });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
