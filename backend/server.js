const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const dotenv = require('dotenv');
const http = require('http');
const socketIo = require('socket.io');
const path = require('path');
const fs = require('fs');

// Load environment variables
dotenv.config();

// Import routes
const authRoutes = require('./routes/auth');
const userRoutes = require('./routes/users');
const chatRoutes = require('./routes/chat');
const storyRoutes = require('./routes/stories');
const friendRoutes = require('./routes/friends');
const callRoutes = require('./routes/calls');
const inviteRoutes = require('./routes/invite');
const filterRoutes = require('./routes/filters');
const Call = require('./models/Call');

const app = express();
const server = http.createServer(app);

// Socket.IO setup
const io = socketIo(server, {
  cors: {
    origin: "*",
    methods: ["GET", "POST"]
  }
});

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Create uploads directory if it doesn't exist
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
}

// Serve static files (uploaded media)
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));

// Database connection
mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/snapchat', {
  useNewUrlParser: true,
  useUnifiedTopology: true,
})
.then(() => console.log('MongoDB connected successfully'))
.catch(err => console.error('MongoDB connection error:', err));

// Routes
app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/chat', chatRoutes);
app.use('/api/stories', storyRoutes);
app.use('/api/friends', friendRoutes);
app.use('/api/calls', callRoutes);
app.use('/api/invite', inviteRoutes);
app.use('/api/filters', filterRoutes);

// Health check endpoint
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'Server is running' });
});

app.get('/', (req, res) => {
  res.json({ status: 'OK', service: 'Snap Backend', ts: new Date().toISOString() });
});

// Socket.IO connection handling
io.on('connection', (socket) => {
  console.log('User connected:', socket.id);
  io.pinchLastTimes = io.pinchLastTimes || new Map();
  io.callTimeouts = io.callTimeouts || new Map();

  // Join user's room
  socket.on('join', (userId) => {
    socket.join(userId);
    console.log(`User ${userId} joined their room`);
  });

  // Handle sending messages
  socket.on('send_message', (data) => {
    // Broadcast to recipient
    socket.to(data.recipientId).emit('receive_message', data);
    // Also send back to sender for confirmation
    socket.emit('message_sent', data);
  });

  // Handle typing indicators
  socket.on('typing', (data) => {
    socket.to(data.recipientId).emit('user_typing', {
      userId: data.userId,
      isTyping: data.isTyping
    });
  });

  // Handle message read receipts
  socket.on('message_read', (data) => {
    socket.to(data.senderId).emit('message_read_receipt', {
      messageId: data.messageId,
      readBy: data.userId
    });
  });

  // Handle disconnect
  socket.on('disconnect', () => {
    console.log('User disconnected:', socket.id);
  });

  // --- Call Signaling ---
  socket.on('call:offer', async (data) => {
    try {
      let { callId } = data;
      if (!callId && data.fromUserId && data.toUserId) {
        const call = await Call.create({ callerId: data.fromUserId, calleeId: data.toUserId, type: data.type || 'voice' });
        callId = call._id.toString();
        data.callId = callId;
        const t = setTimeout(async () => {
          try {
            const c = await Call.findById(callId);
            if (c && c.status === 'ringing') {
              c.status = 'missed';
              c.endedAt = new Date();
              c.durationSeconds = 0;
              await c.save();
              io.to(data.fromUserId).emit('call:missed', { callId });
              io.to(data.toUserId).emit('call:missed', { callId });
            }
          } catch {}
          io.callTimeouts.delete(callId);
        }, 30000);
        io.callTimeouts.set(callId, t);
      }
      socket.to(data.toUserId).emit('call:offer', data);
    } catch {}
  });

  socket.on('call:answer', async (data) => {
    try {
      const { callId } = data;
      if (callId && io.callTimeouts.has(callId)) {
        clearTimeout(io.callTimeouts.get(callId));
        io.callTimeouts.delete(callId);
      }
      if (callId) {
        const call = await Call.findById(callId);
        if (call && call.status === 'ringing') {
          call.status = 'answered';
          await call.save();
        }
      }
    } catch {}
    socket.to(data.toUserId).emit('call:answer', data);
  });

  socket.on('call:ice', (data) => {
    // data: { toUserId, fromUserId, candidate }
    socket.to(data.toUserId).emit('call:ice', data);
  });

  socket.on('call:end', async (data) => {
    try {
      const { callId } = data;
      if (callId) {
        const call = await Call.findById(callId);
        if (call) {
          call.status = call.status === 'answered' ? 'ended' : 'missed';
          call.endedAt = new Date();
          call.durationSeconds = Math.max(0, Math.floor((call.endedAt - call.startedAt) / 1000));
          await call.save();
        }
      }
    } catch {}
    socket.to(data.toUserId).emit('call:end', data);
  });
  socket.on('pinch', (data) => {
    const key = `${data.fromUserId}:${data.toUserId}`;
    const now = Date.now();
    const last = io.pinchLastTimes.get(key) || 0;
    const delta = now - last;
    if (delta < 10000) {
      const retryAfter = Math.ceil((10000 - delta) / 1000);
      socket.emit('pinch:block', { reason: 'rate_limit', retryAfter });
      return;
    }
    io.pinchLastTimes.set(key, now);
    socket.to(data.toUserId).emit('pinch', data);
  });
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error(err.stack);
  res.status(500).json({ 
    success: false, 
    message: 'Something went wrong!', 
    error: process.env.NODE_ENV === 'development' ? err.message : undefined 
  });
});

let PORT = Number(process.env.PORT) || 5000;
const startServer = (p) => {
  server.listen(p, () => {
    console.log(`Server running on port ${p}`);
  });
};
server.on('error', (err) => {
  if (err && err.code === 'EADDRINUSE') {
    PORT = PORT + 1;
    startServer(PORT);
  } else {
    throw err;
  }
});
startServer(PORT);

module.exports = { app, io };

