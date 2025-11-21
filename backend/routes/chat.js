const express = require('express');
const Chat = require('../models/Chat');
const Message = require('../models/Message');
const User = require('../models/User');
const { protect } = require('../middleware/auth');
const { uploadSingle, getFileUrl } = require('../middleware/upload');

const router = express.Router();

// @route   GET /api/chat
// @desc    Get all chats for current user
// @access  Private
router.get('/', protect, async (req, res) => {
  try {
    const chats = await Chat.find({
      participants: req.user.id
    })
    .populate('participants', 'name username profileImage avatarImage isOnline lastSeen')
    .populate('lastMessage')
    .sort({ lastMessageTime: -1 });

    // Format chats to exclude current user from participants
    const formattedChats = chats.map(chat => {
      const otherParticipant = chat.participants.find(
        p => p._id.toString() !== req.user.id.toString()
      );
      return {
        id: chat._id,
        participant: otherParticipant,
        lastMessage: chat.lastMessage,
        lastMessageTime: chat.lastMessageTime,
        unreadCount: chat.unreadCount.get(req.user.id) || 0
      };
    });

    res.json({
      success: true,
      chats: formattedChats
    });
  } catch (error) {
    console.error('Get chats error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   GET /api/chat/:chatId/messages
// @desc    Get messages for a specific chat
// @access  Private
router.get('/:chatId/messages', protect, async (req, res) => {
  try {
    const { chatId } = req.params;
    const { page = 1, limit = 50 } = req.query;

    // Verify user is part of this chat
    const chat = await Chat.findById(chatId);
    if (!chat || !chat.participants.includes(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to access this chat'
      });
    }

    const messages = await Message.find({ chatId })
      .populate('senderId', 'name username profileImage')
      .sort({ createdAt: -1 })
      .limit(limit * 1)
      .skip((page - 1) * limit);

    // Reset unread count
    chat.unreadCount.set(req.user.id, 0);
    await chat.save();

    res.json({
      success: true,
      messages: messages.reverse() // Reverse to show oldest first
    });
  } catch (error) {
    console.error('Get messages error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/chat
// @desc    Create or get existing chat
// @access  Private
router.post('/', protect, async (req, res) => {
  try {
    const { recipientId } = req.body;

    if (!recipientId) {
      return res.status(400).json({
        success: false,
        message: 'Recipient ID is required'
      });
    }

    // Check if chat already exists
    let chat = await Chat.findOne({
      participants: { $all: [req.user.id, recipientId] }
    });

    if (!chat) {
      // Create new chat
      chat = await Chat.create({
        participants: [req.user.id, recipientId],
        unreadCount: new Map()
      });
    }

    await chat.populate('participants', 'name username profileImage avatarImage isOnline lastSeen');
    const otherParticipant = chat.participants.find(
      p => p._id.toString() !== req.user.id.toString()
    );

    res.json({
      success: true,
      chat: {
        id: chat._id,
        participant: otherParticipant
      }
    });
  } catch (error) {
    console.error('Create chat error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/chat/:chatId/messages
// @desc    Send a message
// @access  Private
router.post('/:chatId/messages', protect, uploadSingle, async (req, res) => {
  try {
    const { chatId } = req.params;
    const { content, type = 'text', recipientId } = req.body;

    // Verify user is part of this chat
    const chat = await Chat.findById(chatId);
    if (!chat || !chat.participants.includes(req.user.id)) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to send messages in this chat'
      });
    }

    let mediaUrl = null;
    if (req.file) {
      mediaUrl = getFileUrl(req, req.file);
    }

    // Create message
    const message = await Message.create({
      chatId,
      senderId: req.user.id,
      recipientId: recipientId || chat.participants.find(p => p.toString() !== req.user.id.toString()),
      content: content || (req.file ? 'Media' : ''),
      type: req.file ? (req.file.mimetype.startsWith('image/') ? 'image' : req.file.mimetype.startsWith('video/') ? 'video' : 'audio') : type,
      mediaUrl,
      status: 'sent'
    });

    // Update chat
    chat.lastMessage = message._id;
    chat.lastMessageTime = new Date();
    const recipientUnread = chat.unreadCount.get(recipientId) || 0;
    chat.unreadCount.set(recipientId, recipientUnread + 1);
    await chat.save();

    await message.populate('senderId', 'name username profileImage');

    res.json({
      success: true,
      message
    });
  } catch (error) {
    console.error('Send message error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   PUT /api/chat/messages/:messageId/read
// @desc    Mark message as read
// @access  Private
router.put('/messages/:messageId/read', protect, async (req, res) => {
  try {
    const { messageId } = req.params;

    const message = await Message.findById(messageId);
    if (!message) {
      return res.status(404).json({
        success: false,
        message: 'Message not found'
      });
    }

    // Only recipient can mark as read
    if (message.recipientId.toString() !== req.user.id.toString()) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized'
      });
    }

    message.status = 'read';
    message.isOpenedByRecipient = true;
    message.openedAt = new Date();
    await message.save();

    // Update chat unread count
    const chat = await Chat.findById(message.chatId);
    if (chat) {
      const unread = chat.unreadCount.get(req.user.id) || 0;
      if (unread > 0) {
        chat.unreadCount.set(req.user.id, unread - 1);
        await chat.save();
      }
    }

    res.json({
      success: true,
      message
    });
  } catch (error) {
    console.error('Mark message read error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   DELETE /api/chat/messages/:messageId
// @desc    Delete a message
// @access  Private
router.delete('/messages/:messageId', protect, async (req, res) => {
  try {
    const { messageId } = req.params;

    const message = await Message.findById(messageId);
    if (!message) {
      return res.status(404).json({
        success: false,
        message: 'Message not found'
      });
    }

    // Only sender can delete
    if (message.senderId.toString() !== req.user.id.toString()) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to delete this message'
      });
    }

    await Message.findByIdAndDelete(messageId);

    res.json({
      success: true,
      message: 'Message deleted successfully'
    });
  } catch (error) {
    console.error('Delete message error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

module.exports = router;

