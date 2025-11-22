const express = require('express');
const router = express.Router();
const portfolioController = require('../controllers/portfolioController');
const authMiddleware = require('../middleware/authMiddleware');

// PUBLIC
router.get('/public', portfolioController.getAllItemsPublic);
router.get('/:id/public', portfolioController.getItemByIdPublic);

// PROTECTED
router.use(authMiddleware);
router.get('/', portfolioController.getAllItems);
router.get('/:id', portfolioController.getItemById);
router.post('/', portfolioController.createItem);
router.put('/:id', portfolioController.updateItem);
router.delete('/:id', portfolioController.deleteItem);

module.exports = router;
