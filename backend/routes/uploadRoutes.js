const express = require('express');
const path = require('path');
const upload = require('../middleware/uploadMiddleware');

const router = express.Router();

// POST /api/upload
router.post('/', upload.single('image'), (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ message: 'Tidak ada file yang diupload' });
    }

    // path relatif yang bisa dipakai di frontend
    const filePath = `/uploads/${req.file.filename}`;
    const fullUrl = `${req.protocol}://${req.get('host')}${filePath}`;

    return res.status(201).json({
      message: 'Upload berhasil',
      fileName: req.file.filename,
      path: filePath,
      url: fullUrl, // ini yang nanti disimpan di kolom image_url
    });
  } catch (error) {
    console.error('Upload error:', error);
    return res
      .status(500)
      .json({ message: 'Terjadi kesalahan saat upload file' });
  }
});

module.exports = router;
