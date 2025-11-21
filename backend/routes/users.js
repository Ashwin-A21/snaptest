const express = require('express');
const User = require('../models/User');
const { protect } = require('../middleware/auth');
const { uploadSingle, getFileUrl } = require('../middleware/upload');

const router = express.Router();

// @route   GET /api/users/:id
// @desc    Get user profile by ID
// @access  Private
router.get('/:id', protect, async (req, res) => {
  try {
    const user = await User.findById(req.params.id).select('-password');
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    res.json({
      success: true,
      user
    });
  } catch (error) {
    console.error('Get user error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   PUT /api/users/profile
// @desc    Update user profile
// @access  Private
router.put('/profile', protect, async (req, res) => {
  try {
    const { name, username, birthday, verificationId } = req.body;
    const updateData = {};

    if (name) updateData.name = name;
    if (username) updateData.username = username;
    if (birthday) updateData.birthday = birthday;
    if (verificationId) updateData.verificationId = verificationId;

    updateData.updatedAt = new Date();

    const user = await User.findByIdAndUpdate(
      req.user.id,
      updateData,
      { new: true, runValidators: true }
    ).select('-password');

    res.json({
      success: true,
      user
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/users/profile-image
// @desc    Upload profile image
// @access  Private
router.post('/profile-image', protect, uploadSingle, async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'No file uploaded'
      });
    }

    const fileUrl = getFileUrl(req, req.file);
    const user = await User.findByIdAndUpdate(
      req.user.id,
      { profileImage: fileUrl, updatedAt: new Date() },
      { new: true }
    ).select('-password');

    res.json({
      success: true,
      user,
      imageUrl: fileUrl
    });
  } catch (error) {
    console.error('Upload profile image error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/users/avatar-image
// @desc    Upload avatar image
// @access  Private
router.post('/avatar-image', protect, uploadSingle, async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'No file uploaded'
      });
    }

    const fileUrl = getFileUrl(req, req.file);
    const user = await User.findByIdAndUpdate(
      req.user.id,
      { avatarImage: fileUrl, updatedAt: new Date() },
      { new: true }
    ).select('-password');

    res.json({
      success: true,
      user,
      imageUrl: fileUrl
    });
  } catch (error) {
    console.error('Upload avatar image error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   PUT /api/users/privacy-settings
// @desc    Update privacy settings
// @access  Private
router.put('/privacy-settings', protect, async (req, res) => {
  try {
    const { lastSeenVisible, onlineVisible, blockScreenshot } = req.body;
    const updateData = {};

    if (lastSeenVisible !== undefined) {
      updateData['privacySettings.lastSeenVisible'] = lastSeenVisible;
    }
    if (onlineVisible !== undefined) {
      updateData['privacySettings.onlineVisible'] = onlineVisible;
    }
    if (blockScreenshot !== undefined) {
      updateData['privacySettings.blockScreenshot'] = blockScreenshot;
    }

    updateData.updatedAt = new Date();

    const user = await User.findByIdAndUpdate(
      req.user.id,
      updateData,
      { new: true }
    ).select('-password');

    res.json({
      success: true,
      user
    });
  } catch (error) {
    console.error('Update privacy settings error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   GET /api/users/search
// @desc    Search users by username or phone number
// @access  Private
router.get('/search', protect, async (req, res) => {
  try {
    const { query } = req.query;
    if (!query) {
      return res.status(400).json({
        success: false,
        message: 'Search query is required'
      });
    }

    const users = await User.find({
      $or: [
        { username: { $regex: query, $options: 'i' } },
        { phoneNumber: { $regex: query, $options: 'i' } },
        { name: { $regex: query, $options: 'i' } }
      ],
      _id: { $ne: req.user.id } // Exclude current user
    }).select('-password').limit(20);

    res.json({
      success: true,
      users
    });
  } catch (error) {
    console.error('Search users error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

module.exports = router;

