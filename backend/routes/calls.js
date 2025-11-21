const express = require('express');
const Call = require('../models/Call');
const { protect } = require('../middleware/auth');

const router = express.Router();

router.get('/', protect, async (req, res) => {
  try {
    const calls = await Call.find({
      $or: [{ callerId: req.user.id }, { calleeId: req.user.id }]
    }).sort({ startedAt: -1 });
    res.json({ success: true, calls });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

router.post('/start', protect, async (req, res) => {
  try {
    const { calleeId, type } = req.body;
    if (!calleeId || !type) return res.status(400).json({ success: false });
    const call = await Call.create({ callerId: req.user.id, calleeId, type });
    res.status(201).json({ success: true, call });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

router.post('/answer', protect, async (req, res) => {
  try {
    const { callId } = req.body;
    const call = await Call.findById(callId);
    if (!call) return res.status(404).json({ success: false });
    call.status = 'answered';
    await call.save();
    res.json({ success: true, call });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

router.post('/end', protect, async (req, res) => {
  try {
    const { callId, missed } = req.body;
    const call = await Call.findById(callId);
    if (!call) return res.status(404).json({ success: false });
    call.status = missed ? 'missed' : 'ended';
    call.endedAt = new Date();
    call.durationSeconds = Math.max(0, Math.floor((call.endedAt - call.startedAt) / 1000));
    await call.save();
    res.json({ success: true, call });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

module.exports = router;