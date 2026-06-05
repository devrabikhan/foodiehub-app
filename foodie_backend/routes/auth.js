// routes/auth.js
const router     = require('express').Router();
const bcrypt     = require('bcryptjs');
const jwt        = require('jsonwebtoken');
const crypto     = require('crypto');
const nodemailer = require('nodemailer');
const db         = require('../config/db');
const authMw     = require('../middleware/auth');

const sign = (id) =>
  jwt.sign({ id }, process.env.JWT_SECRET, { expiresIn: process.env.JWT_EXPIRES_IN || '7d' });

// ── REGISTER ──────────────────────────────────────────────────────────────────
router.post('/register', async (req, res) => {
  try {
    const { name, email, password, phone, address } = req.body;
    if (!name || !email || !password)
      return res.status(400).json({ success: false, message: 'Name, email and password are required' });

    const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length)
      return res.status(409).json({ success: false, message: 'Email already registered' });

    const hash = await bcrypt.hash(password, 12);
    const [result] = await db.query(
      'INSERT INTO users (name, email, password, phone, address) VALUES (?,?,?,?,?)',
      [name, email, hash, phone || null, address || null]
    );
    const token = sign(result.insertId);
    res.status(201).json({
      success: true,
      message: 'Registration successful',
      token,
      user: { id: result.insertId, name, email, phone, address }
    });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── LOGIN ─────────────────────────────────────────────────────────────────────
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password)
      return res.status(400).json({ success: false, message: 'Email and password required' });

    const [rows] = await db.query('SELECT * FROM users WHERE email = ? AND is_active = 1', [email]);
    if (!rows.length)
      return res.status(401).json({ success: false, message: 'Invalid credentials' });

    const user = rows[0];
    const match = await bcrypt.compare(password, user.password);
    if (!match)
      return res.status(401).json({ success: false, message: 'Invalid credentials' });

    const token = sign(user.id);
    const { password: _, reset_token: __, reset_token_expiry: ___, ...safeUser } = user;
    res.json({ success: true, message: 'Login successful', token, user: safeUser });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── GET PROFILE ───────────────────────────────────────────────────────────────
router.get('/profile', authMw, async (req, res) => {
  try {
    const [rows] = await db.query(
      'SELECT id, name, email, phone, address, profile_image, created_at FROM users WHERE id = ?',
      [req.userId]
    );
    if (!rows.length) return res.status(404).json({ success: false, message: 'User not found' });
    res.json({ success: true, user: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── UPDATE PROFILE ────────────────────────────────────────────────────────────
router.put('/profile', authMw, async (req, res) => {
  try {
    const { name, phone, address, profile_image } = req.body;
    await db.query(
      'UPDATE users SET name=?, phone=?, address=?, profile_image=? WHERE id=?',
      [name, phone || null, address || null, profile_image || null, req.userId]
    );
    const [rows] = await db.query(
      'SELECT id, name, email, phone, address, profile_image FROM users WHERE id=?',
      [req.userId]
    );
    res.json({ success: true, message: 'Profile updated', user: rows[0] });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── CHANGE PASSWORD ───────────────────────────────────────────────────────────
router.put('/change-password', authMw, async (req, res) => {
  try {
    const { currentPassword, newPassword } = req.body;
    const [rows] = await db.query('SELECT password FROM users WHERE id=?', [req.userId]);
    if (!rows.length) return res.status(404).json({ success: false, message: 'User not found' });

    const match = await bcrypt.compare(currentPassword, rows[0].password);
    if (!match) return res.status(400).json({ success: false, message: 'Current password is incorrect' });

    const hash = await bcrypt.hash(newPassword, 12);
    await db.query('UPDATE users SET password=? WHERE id=?', [hash, req.userId]);
    res.json({ success: true, message: 'Password changed successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── DELETE ACCOUNT ────────────────────────────────────────────────────────────
router.delete('/account', authMw, async (req, res) => {
  try {
    await db.query('UPDATE users SET is_active=0 WHERE id=?', [req.userId]);
    res.json({ success: true, message: 'Account deactivated successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── FORGOT PASSWORD ───────────────────────────────────────────────────────────
router.post('/forgot-password', async (req, res) => {
  try {
    const { email } = req.body;
    const [rows] = await db.query('SELECT id, name FROM users WHERE email=?', [email]);
    // Always return success to prevent email enumeration
    if (!rows.length) return res.json({ success: true, message: 'If that email exists, a reset link was sent.' });

    const token  = crypto.randomBytes(32).toString('hex');
    const expiry = new Date(Date.now() + 60 * 60 * 1000); // 1 hour
    await db.query('UPDATE users SET reset_token=?, reset_token_expiry=? WHERE id=?', [token, expiry, rows[0].id]);

    // Send email (configure SMTP in .env)
    if (process.env.SMTP_USER) {
      const transporter = nodemailer.createTransport({
        host: process.env.SMTP_HOST,
        port: parseInt(process.env.SMTP_PORT || '587'),
        auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS }
      });
      await transporter.sendMail({
        from: process.env.FROM_EMAIL,
        to:   email,
        subject: 'Foodie Hub — Password Reset',
        html: `<p>Hi ${rows[0].name},</p>
               <p>Your password reset token is: <strong>${token}</strong></p>
               <p>It expires in 1 hour.</p>`
      });
    }
    res.json({ success: true, message: 'If that email exists, a reset link was sent.', debug_token: process.env.NODE_ENV === 'development' ? token : undefined });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

// ── RESET PASSWORD ────────────────────────────────────────────────────────────
router.post('/reset-password', async (req, res) => {
  try {
    const { token, newPassword } = req.body;
    const [rows] = await db.query(
      'SELECT id FROM users WHERE reset_token=? AND reset_token_expiry > NOW()',
      [token]
    );
    if (!rows.length) return res.status(400).json({ success: false, message: 'Token invalid or expired' });

    const hash = await bcrypt.hash(newPassword, 12);
    await db.query('UPDATE users SET password=?, reset_token=NULL, reset_token_expiry=NULL WHERE id=?', [hash, rows[0].id]);
    res.json({ success: true, message: 'Password reset successfully' });
  } catch (err) {
    res.status(500).json({ success: false, message: err.message });
  }
});

module.exports = router;
