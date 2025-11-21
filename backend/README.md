# Snapchat-like Social Media Backend API

A comprehensive Node.js/Express backend for a Snapchat-like social media application built for Flutter Android.

## Features

- ✅ User Authentication (Register, Login, JWT)
- ✅ User Profiles (Update profile, upload images)
- ✅ Friends Management (Send requests, accept/reject, block)
- ✅ Real-time Chat/Messaging (Text, Images, Videos, Audio)
- ✅ Stories (24-hour expiring stories)
- ✅ Media Upload (Images, Videos, Audio)
- ✅ Privacy Settings
- ✅ Socket.IO for real-time communication

## Tech Stack

- **Node.js** - Runtime environment
- **Express.js** - Web framework
- **MongoDB** - Database (use MongoDB Atlas free tier)
- **Mongoose** - ODM for MongoDB
- **JWT** - Authentication
- **Socket.IO** - Real-time communication
- **Multer** - File upload handling
- **bcryptjs** - Password hashing

## Setup Instructions

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Configure Environment Variables

Create a `.env` file in the backend directory:

```env
PORT=5000
NODE_ENV=development

# MongoDB Connection (Use MongoDB Atlas free tier)
MONGODB_URI= mongodb+srv://testuser:testuser123@cluster0.0ieyvas.mongodb.net/?appName=Cluster0

# JWT Secret (Change this to a random string)
JWT_SECRET=your_super_secret_jwt_key_change_this_in_production

# JWT Expiration
JWT_EXPIRE=7d

# File Upload Configuration
MAX_FILE_SIZE=10485760
UPLOAD_PATH=./uploads

# CORS Origin
CORS_ORIGIN=*
```

### 3. MongoDB Setup (Free Tier)

1. Go to [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Create a free account
3. Create a new cluster (free tier M0)
4. Create a database user
5. Whitelist your IP address (or use 0.0.0.0/0 for development)
6. Get your connection string and update `MONGODB_URI` in `.env`

### 4. Run the Server

**Development mode (with auto-reload):**
```bash
npm run dev
```

**Production mode:**
```bash
npm start
```

The server will run on `http://localhost:5000` (or the PORT specified in .env)

## API Endpoints

### Authentication

- `POST /api/auth/register` - Register a new user
- `POST /api/auth/login` - Login user
- `GET /api/auth/me` - Get current user (Protected)
- `POST /api/auth/logout` - Logout user (Protected)

### Users

- `GET /api/users/:id` - Get user profile by ID (Protected)
- `PUT /api/users/profile` - Update user profile (Protected)
- `POST /api/users/profile-image` - Upload profile image (Protected)
- `POST /api/users/avatar-image` - Upload avatar image (Protected)
- `PUT /api/users/privacy-settings` - Update privacy settings (Protected)
- `GET /api/users/search?query=username` - Search users (Protected)

### Friends

- `GET /api/friends` - Get all friends (Protected)
- `GET /api/friends/pending` - Get pending friend requests (Protected)
- `POST /api/friends/request` - Send friend request (Protected)
- `PUT /api/friends/:friendshipId/accept` - Accept friend request (Protected)
- `PUT /api/friends/:friendshipId/reject` - Reject friend request (Protected)
- `DELETE /api/friends/:friendshipId` - Remove friend (Protected)
- `POST /api/friends/:friendId/block` - Block a user (Protected)

### Chat

- `GET /api/chat` - Get all chats (Protected)
- `GET /api/chat/:chatId/messages` - Get messages for a chat (Protected)
- `POST /api/chat` - Create or get existing chat (Protected)
- `POST /api/chat/:chatId/messages` - Send a message (Protected)
- `PUT /api/chat/messages/:messageId/read` - Mark message as read (Protected)
- `DELETE /api/chat/messages/:messageId` - Delete a message (Protected)

### Stories

- `GET /api/stories` - Get all stories from friends (Protected)
- `GET /api/stories/my` - Get current user's stories (Protected)
- `POST /api/stories` - Create a new story (Protected)
- `POST /api/stories/:storyId/view` - Mark story as viewed (Protected)
- `DELETE /api/stories/:storyId` - Delete a story (Protected)

## Socket.IO Events

### Client → Server

- `join` - Join user's room (pass userId)
- `send_message` - Send a message
- `typing` - Send typing indicator
- `message_read` - Mark message as read

### Server → Client

- `receive_message` - Receive a new message
- `message_sent` - Confirmation of sent message
- `user_typing` - User is typing
- `message_read_receipt` - Message read receipt

## Request/Response Examples

### Register User

**Request:**
```json
POST /api/auth/register
{
  "name": "John Doe",
  "username": "johndoe",
  "email": "john@example.com",
  "phoneNumber": "1234567890",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "507f1f77bcf86cd799439011",
    "name": "John Doe",
    "username": "johndoe",
    "email": "john@example.com",
    "phoneNumber": "1234567890"
  }
}
```

### Send Message

**Request:**
```json
POST /api/chat/:chatId/messages
Content-Type: multipart/form-data

{
  "content": "Hello!",
  "type": "text",
  "recipientId": "507f1f77bcf86cd799439012"
}
```

## Authentication

All protected routes require a JWT token in the Authorization header:

```
Authorization: Bearer <your_jwt_token>
```

## File Uploads

Media files are uploaded using `multipart/form-data`. Files are stored in the `uploads/` directory and organized by type:
- `uploads/images/` - Image files
- `uploads/videos/` - Video files
- `uploads/audio/` - Audio files

## Free Hosting Options

### Backend Hosting (Free Tier)

1. **Render.com** - Free tier available
2. **Railway.app** - Free tier available
3. **Heroku** - Limited free tier
4. **Vercel** - For serverless functions
5. **Fly.io** - Free tier available

### Database

- **MongoDB Atlas** - Free tier (512MB storage)

### File Storage (Optional - for production)

- **Cloudinary** - Free tier (25GB storage)
- **AWS S3** - Free tier (5GB for 12 months)
- **Firebase Storage** - Free tier (5GB)

## Development Notes

- Stories automatically expire after 24 hours
- Messages can be set to expire (for snaps)
- Unread message counts are tracked per chat
- Real-time updates via Socket.IO
- File size limit: 10MB (configurable)

## License

ISC

