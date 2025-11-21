const express = require('express');
const Friend = require('../models/Friend');
const User = require('../models/User');
const { protect } = require('../middleware/auth');

const router = express.Router();

// @route   GET /api/friends
// @desc    Get all friends
// @access  Private
router.get('/', protect, async (req, res) => {
  try {
    const friendships = await Friend.find({
      $or: [
        { userId: req.user.id, status: 'accepted' },
        { friendId: req.user.id, status: 'accepted' }
      ]
    })
    .populate('userId', 'name username profileImage avatarImage isOnline lastSeen')
    .populate('friendId', 'name username profileImage avatarImage isOnline lastSeen');

    const friends = friendships.map(friendship => {
      const friend = friendship.userId._id.toString() === req.user.id.toString()
        ? friendship.friendId
        : friendship.userId;
      return {
        id: friendship._id,
        friend,
        status: friendship.status,
        createdAt: friendship.createdAt
      };
    });

    res.json({
      success: true,
      friends
    });
  } catch (error) {
    console.error('Get friends error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   GET /api/friends/pending
// @desc    Get pending friend requests
// @access  Private
router.get('/pending', protect, async (req, res) => {
  try {
    const pendingRequests = await Friend.find({
      $or: [
        { friendId: req.user.id, status: 'pending' },
        { userId: req.user.id, status: 'pending' }
      ]
    })
    .populate('userId', 'name username profileImage avatarImage')
    .populate('friendId', 'name username profileImage avatarImage')
    .populate('requestedBy', 'name username profileImage avatarImage');

    const requests = pendingRequests.map(request => {
      const isIncoming = request.friendId._id.toString() === req.user.id.toString();
      const otherUser = isIncoming ? request.userId : request.friendId;
      return {
        id: request._id,
        user: otherUser,
        isIncoming,
        requestedBy: request.requestedBy,
        createdAt: request.createdAt
      };
    });

    res.json({
      success: true,
      requests
    });
  } catch (error) {
    console.error('Get pending requests error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/friends/request
// @desc    Send friend request
// @access  Private
router.post('/request', protect, async (req, res) => {
  try {
    const { friendId } = req.body;

    if (!friendId) {
      return res.status(400).json({
        success: false,
        message: 'Friend ID is required'
      });
    }

    if (friendId === req.user.id.toString()) {
      return res.status(400).json({
        success: false,
        message: 'Cannot send friend request to yourself'
      });
    }

    // Check if friendship already exists
    const existingFriendship = await Friend.findOne({
      $or: [
        { userId: req.user.id, friendId },
        { userId: friendId, friendId: req.user.id }
      ]
    });

    if (existingFriendship) {
      return res.status(400).json({
        success: false,
        message: 'Friendship already exists or request already sent'
      });
    }

    // Create friend request
    const friendship = await Friend.create({
      userId: req.user.id,
      friendId,
      status: 'pending',
      requestedBy: req.user.id
    });

    await friendship.populate('friendId', 'name username profileImage avatarImage');

    res.status(201).json({
      success: true,
      friendship
    });
  } catch (error) {
    console.error('Send friend request error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   PUT /api/friends/:friendshipId/accept
// @desc    Accept friend request
// @access  Private
router.put('/:friendshipId/accept', protect, async (req, res) => {
  try {
    const { friendshipId } = req.params;

    const friendship = await Friend.findById(friendshipId);
    if (!friendship) {
      return res.status(404).json({
        success: false,
        message: 'Friend request not found'
      });
    }

    // Verify user is the recipient
    if (friendship.friendId.toString() !== req.user.id.toString()) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to accept this request'
      });
    }

    friendship.status = 'accepted';
    friendship.updatedAt = new Date();
    await friendship.save();

    await friendship.populate('userId', 'name username profileImage avatarImage');
    await friendship.populate('friendId', 'name username profileImage avatarImage');

    res.json({
      success: true,
      friendship
    });
  } catch (error) {
    console.error('Accept friend request error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   PUT /api/friends/:friendshipId/reject
// @desc    Reject friend request
// @access  Private
router.put('/:friendshipId/reject', protect, async (req, res) => {
  try {
    const { friendshipId } = req.params;

    const friendship = await Friend.findById(friendshipId);
    if (!friendship) {
      return res.status(404).json({
        success: false,
        message: 'Friend request not found'
      });
    }

    // Verify user is the recipient
    if (friendship.friendId.toString() !== req.user.id.toString()) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to reject this request'
      });
    }

    await Friend.findByIdAndDelete(friendshipId);

    res.json({
      success: true,
      message: 'Friend request rejected'
    });
  } catch (error) {
    console.error('Reject friend request error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   DELETE /api/friends/:friendshipId
// @desc    Remove friend or cancel request
// @access  Private
router.delete('/:friendshipId', protect, async (req, res) => {
  try {
    const { friendshipId } = req.params;

    const friendship = await Friend.findById(friendshipId);
    if (!friendship) {
      return res.status(404).json({
        success: false,
        message: 'Friendship not found'
      });
    }

    // Verify user is part of this friendship
    if (friendship.userId.toString() !== req.user.id.toString() &&
        friendship.friendId.toString() !== req.user.id.toString()) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized'
      });
    }

    await Friend.findByIdAndDelete(friendshipId);

    res.json({
      success: true,
      message: 'Friend removed successfully'
    });
  } catch (error) {
    console.error('Remove friend error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/friends/:friendId/block
// @desc    Block a user
// @access  Private
router.post('/:friendId/block', protect, async (req, res) => {
  try {
    const { friendId } = req.params;

    // Find existing friendship or create blocked relationship
    let friendship = await Friend.findOne({
      $or: [
        { userId: req.user.id, friendId },
        { userId: friendId, friendId: req.user.id }
      ]
    });

    if (friendship) {
      friendship.status = 'blocked';
      friendship.updatedAt = new Date();
      await friendship.save();
    } else {
      friendship = await Friend.create({
        userId: req.user.id,
        friendId,
        status: 'blocked',
        requestedBy: req.user.id
      });
    }

    res.json({
      success: true,
      message: 'User blocked successfully',
      friendship
    });
  } catch (error) {
    console.error('Block user error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

module.exports = router;

