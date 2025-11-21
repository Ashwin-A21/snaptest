const mongoose = require('mongoose');

const messageSchema = new mongoose.Schema({
  chatId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Chat',
    required: true
  },
  senderId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  recipientId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  content: {
    type: String,
    required: true
  },
  type: {
    type: String,
    enum: ['text', 'image', 'video', 'audio', 'snap'],
    default: 'text'
  },
  mediaUrl: {
    type: String,
    default: null
  },
  status: {
    type: String,
    enum: ['sending', 'sent', 'delivered', 'read', 'failed'],
    default: 'sent'
  },
  isOpenedByRecipient: {
    type: Boolean,
    default: false
  },
  openedAt: {
    type: Date,
    default: null
  },
  expiresAt: {
    type: Date,
    default: null // For snaps that expire
  },
  createdAt: {
    type: Date,
    default: Date.now
  }
});

// Indexes for faster queries
messageSchema.index({ chatId: 1, createdAt: -1 });
messageSchema.index({ senderId: 1 });
messageSchema.index({ recipientId: 1 });
messageSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 }); // Auto-delete expired messages

module.exports = mongoose.model('Message', messageSchema);

