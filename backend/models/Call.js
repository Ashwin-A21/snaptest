const mongoose = require('mongoose');

const callSchema = new mongoose.Schema({
  callerId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  calleeId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  type: { type: String, enum: ['voice','video'], required: true },
  status: { type: String, enum: ['ringing','answered','ended','missed'], default: 'ringing' },
  startedAt: { type: Date, default: Date.now },
  endedAt: { type: Date, default: null },
  durationSeconds: { type: Number, default: 0 },
  createdAt: { type: Date, default: Date.now }
});

callSchema.index({ callerId: 1 });
callSchema.index({ calleeId: 1 });

module.exports = mongoose.model('Call', callSchema);