// controllers/portfolioController.js

const db = require('../config/database');

// ----------------------
// GET: semua item (public)
// ----------------------
exports.getAllItemsPublic = async (req, res) => {
  try {
    const [items] = await db.query(
      'SELECT * FROM portfolio_items ORDER BY created_at DESC'
    );

    res.json({
      success: true,
      data: items,
    });
  } catch (error) {
    console.error('Get items (public) error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};

// ----------------------
// GET: semua item milik user login (protected)
// ----------------------
exports.getAllItems = async (req, res) => {
  try {
    const [items] = await db.query(
      'SELECT * FROM portfolio_items WHERE user_id = ? ORDER BY created_at DESC',
      [req.user.userId]
    );

    res.json({
      success: true,
      data: items,
    });
  } catch (error) {
    console.error('Get items (protected) error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};

// ----------------------
// GET: 1 item (public)
// ----------------------
exports.getItemByIdPublic = async (req, res) => {
  try {
    const [items] = await db.query(
      'SELECT * FROM portfolio_items WHERE id = ?',
      [req.params.id]
    );

    if (items.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Item tidak ditemukan',
      });
    }

    res.json({
      success: true,
      data: items[0],
    });
  } catch (error) {
    console.error('Get item (public) error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};

// ----------------------
// GET: 1 item (protected)
// ----------------------
exports.getItemById = async (req, res) => {
  try {
    const [items] = await db.query(
      'SELECT * FROM portfolio_items WHERE id = ? AND user_id = ?',
      [req.params.id, req.user.userId]
    );

    if (items.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Item tidak ditemukan',
      });
    }

    res.json({
      success: true,
      data: items[0],
    });
  } catch (error) {
    console.error('Get item (protected) error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};

// ----------------------
// POST: buat item baru
// ----------------------
exports.createItem = async (req, res) => {
  try {
    const { type, title, description, image_url, date, category } = req.body;

    if (!type || !title || !description) {
      return res.status(400).json({
        success: false,
        message: 'Type, title, dan description harus diisi',
      });
    }

    if (!['project', 'photo', 'certificate'].includes(type)) {
      return res.status(400).json({
        success: false,
        message: 'Type harus: project, photo, atau certificate',
      });
    }

    if (category && !['Web', 'Game', 'Server'].includes(category)) {
      return res.status(400).json({
        success: false,
        message: 'Category harus: Web, Game, atau Server',
      });
    }

    const [result] = await db.query(
      'INSERT INTO portfolio_items (user_id, type, title, description, image_url, date, category) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        req.user.userId,
        type,
        title,
        description,
        image_url || null,
        date || null,
        category || null,
      ]
    );

    const [newItem] = await db.query(
      'SELECT * FROM portfolio_items WHERE id = ?',
      [result.insertId]
    );

    res.status(201).json({
      success: true,
      message: 'Item berhasil ditambahkan',
      data: newItem[0],
    });
  } catch (error) {
    console.error('Create item error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};

// ----------------------
// PUT: update item
// ----------------------
exports.updateItem = async (req, res) => {
  try {
    const { type, title, description, image_url, date, category } = req.body;
    const itemId = req.params.id;

    const [items] = await db.query(
      'SELECT * FROM portfolio_items WHERE id = ? AND user_id = ?',
      [itemId, req.user.userId]
    );

    if (items.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Item tidak ditemukan',
      });
    }

    const updates = [];
    const values = [];

    if (type) {
      if (!['project', 'photo', 'certificate'].includes(type)) {
        return res.status(400).json({
          success: false,
          message: 'Type harus: project, photo, atau certificate',
        });
      }
      updates.push('type = ?');
      values.push(type);
    }

    if (title) {
      updates.push('title = ?');
      values.push(title);
    }

    if (description) {
      updates.push('description = ?');
      values.push(description);
    }

    if (image_url !== undefined) {
      updates.push('image_url = ?');
      values.push(image_url);
    }

    if (date !== undefined) {
      updates.push('date = ?');
      values.push(date);
    }

    if (category !== undefined) {
      if (category && !['Web', 'Game', 'Server'].includes(category)) {
        return res.status(400).json({
          success: false,
          message: 'Category harus: Web, Game, atau Server',
        });
      }
      updates.push('category = ?');
      values.push(category || null);
    }

    if (updates.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Tidak ada data untuk diupdate',
      });
    }

    values.push(itemId, req.user.userId);

    await db.query(
      `UPDATE portfolio_items SET ${updates.join(
        ', '
      )} WHERE id = ? AND user_id = ?`,
      values
    );

    const [updatedItem] = await db.query(
      'SELECT * FROM portfolio_items WHERE id = ?',
      [itemId]
    );

    res.json({
      success: true,
      message: 'Item berhasil diupdate',
      data: updatedItem[0],
    });
  } catch (error) {
    console.error('Update item error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};

// ----------------------
// DELETE: hapus item
// ----------------------
exports.deleteItem = async (req, res) => {
  try {
    const [result] = await db.query(
      'DELETE FROM portfolio_items WHERE id = ? AND user_id = ?',
      [req.params.id, req.user.userId]
    );

    if (result.affectedRows === 0) {
      return res.status(404).json({
        success: false,
        message: 'Item tidak ditemukan',
      });
    }

    res.json({
      success: true,
      message: 'Item berhasil dihapus',
    });
  } catch (error) {
    console.error('Delete item error:', error);
    res.status(500).json({
      success: false,
      message: 'Terjadi kesalahan server',
    });
  }
};
