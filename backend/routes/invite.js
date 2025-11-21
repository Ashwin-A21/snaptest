const express = require('express');
const { v4: uuidv4 } = require('uuid');
const Invite = require('../models/Invite');
const Friend = require('../models/Friend');
const { protect } = require('../middleware/auth');

const router = express.Router();

router.post('/link', protect, async (req, res) => {
  try {
    const code = uuidv4();
    const expires = new Date();
    expires.setDate(expires.getDate() + 7);
    await Invite.create({ inviterId: req.user.id, code, expiresAt: expires });
    const url = `${req.protocol}://${req.get('host')}/invite/${code}`;
    res.json({ success: true, url, code });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

router.post('/redeem', protect, async (req, res) => {
  try {
    const { code } = req.body;
    const invite = await Invite.findOne({ code });
    if (!invite) return res.status(404).json({ success: false });
    if (invite.expiresAt && invite.expiresAt < new Date()) return res.status(400).json({ success: false });
    if (!invite.usedBy) {
      invite.usedBy = req.user.id;
      await invite.save();
      const exists = await Friend.findOne({
        $or: [
          { userId: invite.inviterId, friendId: req.user.id },
          { userId: req.user.id, friendId: invite.inviterId }
        ]
      });
      if (!exists) {
        await Friend.create({ userId: invite.inviterId, friendId: req.user.id, status: 'accepted', requestedBy: invite.inviterId });
      }
    }
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false });
  }
});

module.exports = router;