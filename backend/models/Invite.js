const mongoose = require('mongoose');

const inviteSchema = new mongoose.Schema({
  inviterId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  code: { type: String, required: true, unique: true },
  createdAt: { type: Date, default: Date.now },
  expiresAt: { type: Date, default: null },
  usedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null }
});

inviteSchema.index({ inviterId: 1 });

module.exports = mongoose.model('Invite', inviteSchema);