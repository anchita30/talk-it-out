# Talk It Out Backend API

Base URL (local): `http://localhost:8080`

For physical device testing, use your computer LAN IP instead of localhost, for example:
`http://192.168.1.24:8080`

## Notes

- Current backend uses query-parameter based GET endpoints for both read and write operations.
- Errors are returned as JSON from global exception handler:
  - `error` (string)
  - `status` (number)
  - `timestamp` (ISO-like datetime)

## User Endpoints

### Create anonymous user
- Method: GET
- Path: `/user/anonymous`
- Query: none
- Response: `User`

### Get all users
- Method: GET
- Path: `/user/all`
- Query: none
- Response: `User[]`

### Set intent
- Method: GET
- Path: `/user/setIntent`
- Query:
  - `id` (UUID)
  - `intent` (enum)
- Response: `User`

Supported `intent` values:
- `DATING`
- `FRIENDS`
- `SOUL_TALK`
- `THREE_AM_THOUGHTS`
- `VENT_MODE`
- `SPARK`
- `UNKNOWN`

### Set mood
- Method: GET
- Path: `/user/setMood`
- Query:
  - `id` (UUID)
  - `mood` (enum)
- Response: `User`

Supported `mood` values:
- `HAPPY`
- `EXCITED`
- `CURIOUS`
- `SAD`
- `LONELY`
- `STRESSED`
- `ANXIOUS`
- `BURNT_OUT`
- `DEPRESSED`
- `NEUTRAL`

### Add interest
- Method: GET
- Path: `/user/addInterest`
- Query:
  - `id` (UUID)
  - `interest` (string)
- Response: `User`

### Find best match
- Method: GET
- Path: `/user/match`
- Query:
  - `userId` (UUID)
- Response: `User` (matched stranger)

### Rate user
- Method: GET
- Path: `/user/rate`
- Query:
  - `raterId` (UUID)
  - `ratedId` (UUID)
  - `wouldTalkAgain` (boolean)
- Response: `User` (rated user)

### Report user
- Method: GET
- Path: `/user/report`
- Query:
  - `reporterId` (UUID)
  - `reportedId` (UUID)
- Response: `User` (reported user)

### Block user
- Method: GET
- Path: `/user/block`
- Query:
  - `blockerId` (UUID)
  - `blockedId` (UUID)
- Response: `User` (blocker user)

## Conversation Endpoints

### Create conversation
- Method: GET
- Path: `/conversation/create`
- Query:
  - `userAId` (UUID)
  - `userBId` (UUID)
- Response: `Conversation`

### Activate conversation
- Method: GET
- Path: `/conversation/activate`
- Query:
  - `conversationId` (UUID)
- Response: `Conversation`

### Pause conversation
- Method: GET
- Path: `/conversation/pause`
- Query:
  - `conversationId` (UUID)
- Response: `Conversation`

### Resume conversation
- Method: GET
- Path: `/conversation/resume`
- Query:
  - `conversationId` (UUID)
- Response: `Conversation`

### End conversation
- Method: GET
- Path: `/conversation/end`
- Query:
  - `conversationId` (UUID)
- Response: `Conversation`

### Set Spark duration
- Method: GET
- Path: `/conversation/setDuration`
- Query:
  - `conversationId` (UUID)
  - `minutes` (int, one of 10, 15, 30)
- Response: `Conversation`

### List conversations for user
- Method: GET
- Path: `/conversation/user`
- Query:
  - `userId` (UUID)
- Response: `Conversation[]`

### List all conversations
- Method: GET
- Path: `/conversation/all`
- Query: none
- Response: `Conversation[]`

## Message Endpoints

### Send message
- Method: GET
- Path: `/message/send`
- Query:
  - `conversationId` (UUID)
  - `senderId` (UUID)
  - `content` (string)
- Response: `Message`

### Get all messages for conversation
- Method: GET
- Path: `/message/all`
- Query:
  - `conversationId` (UUID)
- Response: `Message[]`

### Get last N messages
- Method: GET
- Path: `/message/last`
- Query:
  - `conversationId` (UUID)
  - `count` (int)
- Response: `Message[]`

## WebSocket (STOMP)

- Endpoint: `/ws`
- App destination prefix: `/app`
- Broker topic prefix: `/topic`

### Send chat message
- Destination: `/app/chat`
- Body JSON:
```json
{
  "conversationId": "<uuid>",
  "senderId": "<uuid>",
  "content": "hello"
}
```

### Subscribe for conversation updates
- Destination: `/topic/conversation/{conversationId}`
- Message JSON:
```json
{
  "conversationId": "<uuid>",
  "senderId": "<uuid>",
  "content": "hello"
}
```

## Core response shapes

### User
```json
{
  "id": "uuid",
  "anonymousName": "CalmTiger42",
  "intent": "SOUL_TALK",
  "interests": ["Music", "Books"],
  "mood": "CURIOUS",
  "dailyTokens": 4,
  "totalRating": 1,
  "blockedUsers": []
}
```

### Conversation
```json
{
  "id": "uuid",
  "userAId": "uuid",
  "userBId": "uuid",
  "intent": "SPARK",
  "status": "ACTIVE",
  "createdAt": "2026-04-26T10:15:30",
  "lastActivityAt": "2026-04-26T10:18:55",
  "conversationSummary": "",
  "durationMinutes": 15,
  "timerStartedAt": "2026-04-26T10:16:00",
  "timesUp": false
}
```

### Message
```json
{
  "id": "uuid",
  "conversationId": "uuid",
  "senderId": "uuid",
  "content": "hello",
  "sentAt": "2026-04-26T10:19:02"
}
```
