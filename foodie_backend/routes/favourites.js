// routes/favourites.js
const router = require('express').Router();
const db     = require('../config/db');
const authMw = require('../middleware/auth');

// GET — all favourites
router.get('/', authMw, async (req, res) => {
  try {
    const [rows] = await db.query(
      `SELECT fav.id AS fav_id, f.*, c.name AS category_name
       FROM favourites fav
       JOIN food_items f ON f.id=fav.food_item_id
       JOIN categories c ON c.id=f.category_id
       WHERE fav.user_id=?
       ORDER BY fav.created_at DESC`,
      [req.userId]
    );
    res.json({ success: true, favourites: rows });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// POST — add favourite
router.post('/:foodItemId', authMw, async (req, res) => {
  try {
    await db.query(
      'INSERT IGNORE INTO favourites (user_id, food_item_id) VALUES (?,?)',
      [req.userId, req.params.foodItemId]
    );
    res.json({ success: true, message: 'Added to favourites' });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

// DELETE — remove favourite
router.delete('/:foodItemId', authMw, async (req, res) => {
  try {
    await db.query(
      'DELETE FROM favourites WHERE user_id=? AND food_item_id=?',
      [req.userId, req.params.foodItemId]
    );
    res.json({ success: true, message: 'Removed from favourites' });
  } catch (err) { res.status(500).json({ success: false, message: err.message }); }
});

module.exports = router;
