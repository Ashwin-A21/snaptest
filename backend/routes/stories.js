const express = require('express');
const Story = require('../models/Story');
const User = require('../models/User');
const Friend = require('../models/Friend');
const { protect } = require('../middleware/auth');
const { uploadSingle, getFileUrl } = require('../middleware/upload');

const router = express.Router();

// @route   GET /api/stories
// @desc    Get all stories from friends
// @access  Private
router.get('/', protect, async (req, res) => {
  try {
    // Get all friends
    const friendships = await Friend.find({
      $or: [
        { userId: req.user.id, status: 'accepted' },
        { friendId: req.user.id, status: 'accepted' }
      ]
    });

    const friendIds = friendships.map(f => 
      f.userId.toString() === req.user.id.toString() 
        ? f.friendId 
        : f.userId
    );

    // Include current user's own stories
    friendIds.push(req.user.id);

    // Get stories from last 24 hours
    const stories = await Story.find({
      userId: { $in: friendIds },
      expiresAt: { $gt: new Date() }
    })
    .populate('userId', 'name username profileImage avatarImage')
    .sort({ createdAt: -1 });

    // Group stories by user
    const storiesByUser = {};
    stories.forEach(story => {
      const userId = story.userId._id.toString();
      if (!storiesByUser[userId]) {
        storiesByUser[userId] = {
          user: story.userId,
          stories: []
        };
      }
      storiesByUser[userId].stories.push(story);
    });

    res.json({
      success: true,
      stories: Object.values(storiesByUser)
    });
  } catch (error) {
    console.error('Get stories error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   GET /api/stories/my
// @desc    Get current user's stories
// @access  Private
router.get('/my', protect, async (req, res) => {
  try {
    const stories = await Story.find({
      userId: req.user.id,
      expiresAt: { $gt: new Date() }
    })
    .sort({ createdAt: -1 });

    res.json({
      success: true,
      stories
    });
  } catch (error) {
    console.error('Get my stories error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/stories
// @desc    Create a new story
// @access  Private
router.post('/', protect, uploadSingle, async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({
        success: false,
        message: 'Media file is required'
      });
    }

    const { caption = '' } = req.body;
    const mediaUrl = getFileUrl(req, req.file);
    const mediaType = req.file.mimetype.startsWith('image/') ? 'image' : 'video';

    // Stories expire after 24 hours
    const expiresAt = new Date();
    expiresAt.setHours(expiresAt.getHours() + 24);

    const story = await Story.create({
      userId: req.user.id,
      mediaUrl,
      mediaType,
      caption,
      expiresAt
    });

    await story.populate('userId', 'name username profileImage avatarImage');

    res.status(201).json({
      success: true,
      story
    });
  } catch (error) {
    console.error('Create story error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   POST /api/stories/:storyId/view
// @desc    Mark story as viewed
// @access  Private
router.post('/:storyId/view', protect, async (req, res) => {
  try {
    const { storyId } = req.params;

    const story = await Story.findById(storyId);
    if (!story) {
      return res.status(404).json({
        success: false,
        message: 'Story not found'
      });
    }

    // Check if already viewed
    const alreadyViewed = story.views.some(
      view => view.userId.toString() === req.user.id.toString()
    );

    if (!alreadyViewed) {
      story.views.push({
        userId: req.user.id,
        viewedAt: new Date()
      });
      story.viewCount += 1;
      await story.save();
    }

    res.json({
      success: true,
      story
    });
  } catch (error) {
    console.error('View story error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

// @route   DELETE /api/stories/:storyId
// @desc    Delete a story
// @access  Private
router.delete('/:storyId', protect, async (req, res) => {
  try {
    const { storyId } = req.params;

    const story = await Story.findById(storyId);
    if (!story) {
      return res.status(404).json({
        success: false,
        message: 'Story not found'
      });
    }

    // Only owner can delete
    if (story.userId.toString() !== req.user.id.toString()) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to delete this story'
      });
    }

    await Story.findByIdAndDelete(storyId);

    res.json({
      success: true,
      message: 'Story deleted successfully'
    });
  } catch (error) {
    console.error('Delete story error:', error);
    res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
});

module.exports = router;

