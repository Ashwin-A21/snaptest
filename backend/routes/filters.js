const express = require('express');
const Filter = require('../models/Filter');
const router = express.Router();

router.get('/', async (req, res) => {
  try {
    let filters = await Filter.find({}).sort({ createdAt: -1 });
    if (filters.length === 0) {
      filters = await Filter.insertMany([
        { name: 'Classic', type: 'color', assetUrl: null },
        { name: 'AR Glasses', type: 'ar', assetUrl: null },
        { name: 'AR Dog', type: 'ar', assetUrl: null }
      ]);
    }
    res.json({ success: true, filters });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

module.exports = router;