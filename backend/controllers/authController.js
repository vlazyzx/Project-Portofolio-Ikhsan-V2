// ============================================
// controllers/authController.js (PLAINTEXT VERSION)
// ============================================
const db = require('../config/database');
const jwt = require('jsonwebtoken');

// Register new user (PLAINTEXT PASSWORD)
exports.register = async (req, res) => {
  try {
    const { username, password, email } = req.body;

    // Check if user exists
    const [existingUser] = await db.query(
      'SELECT * FROM users WHERE username = ? OR email = ?',
      [username, email]
    );

    if (existingUser.length > 0) {
      return res.status(400).json({
        success: false,
        message: 'Username atau email sudah terdaftar'
      });
    }

    // Insert user WITHOUT hashing password
    const [result] = await db.query(
      'INSERT INTO users (username, password, email) VALUES (?, ?, ?)',
      [username, password, email]
    );

    res.status(201).json({
      success: true,
      message: 'User berhasil didaftarkan',
      data: { userId: result.insertId }
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server'
    });
  }
};

// Login user (PLAINTEXT PASSWORD)
exports.login = async (req, res) => {
  try {
    const { username, password } = req.body;

    // Get user from database
    const [users] = await db.query(
      'SELECT * FROM users WHERE username = ?',
      [username]
    );

    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Username atau password salah'
      });
    }

    const user = users[0];

    // Direct password comparison (PLAINTEXT)
    if (password !== user.password) {
      return res.status(401).json({
        success: false,
        message: 'Username atau password salah'
      });
    }

    // Generate JWT token
    const token = jwt.sign(
      { userId: user.id, username: user.username },
      process.env.JWT_SECRET,
      { expiresIn: '24h' }
    );

    res.json({
      success: true,
      message: 'Login berhasil',
      data: {
        token,
        user: {
          id: user.id,
          username: user.username,
          email: user.email,
          full_name: user.full_name,
          role: user.role
        }
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server'
    });
  }
};

// Get current user
exports.getCurrentUser = async (req, res) => {
  try {
    const [users] = await db.query(
      'SELECT id, username, email, full_name, bio, profile_image, phone, location, role, created_at FROM users WHERE id = ?',
      [req.user.userId]
    );

    if (users.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User tidak ditemukan'
      });
    }

    res.json({
      success: true,
      data: users[0]
    });
  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server'
    });
  }
};

// Update user profile
exports.updateProfile = async (req, res) => {
  try {
    const { full_name, bio, phone, location, website, github_url, linkedin_url, twitter_url } = req.body;
    const userId = req.user.userId;

    const [result] = await db.query(
      `UPDATE users SET 
        full_name = ?, 
        bio = ?, 
        phone = ?, 
        location = ?, 
        website = ?, 
        github_url = ?, 
        linkedin_url = ?, 
        twitter_url = ?
      WHERE id = ?`,
      [full_name, bio, phone, location, website, github_url, linkedin_url, twitter_url, userId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'User tidak ditemukan'
      });
    }

    res.json({
      success: true,
      message: 'Profile berhasil diupdate'
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server'
    });
  }
};

// Change password (PLAINTEXT)
exports.changePassword = async (req, res) => {
  try {
    const { old_password, new_password } = req.body;
    const userId = req.user.userId;

    // Get current password
    const [users] = await db.query(
      'SELECT password FROM users WHERE id = ?',
      [userId]
    );

    if (users.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'User tidak ditemukan'
      });
    }

    // Check old password (PLAINTEXT)
    if (old_password !== users[0].password) {
      return res.status(400).json({
        success: false,
        message: 'Password lama salah'
      });
    }

    // Update password (PLAINTEXT)
    await db.query(
      'UPDATE users SET password = ? WHERE id = ?',
      [new_password, userId]
    );

    res.json({
      success: true,
      message: 'Password berhasil diubah'
    });
  } catch (error) {
    console.error('Change password error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server'
    });
  }
};