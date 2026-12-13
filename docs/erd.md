# Entity Relationship Diagram — Immuno

Diagram relasi basis data MySQL (Prisma) sesuai Bagian 6 `00_MASTER_CONTEXT.md`.

```mermaid
erDiagram
  User ||--|| Profile : has
  User ||--|| UserSettings : has
  User ||--o{ ProfileCondition : has
  User ||--o{ PasswordResetToken : requests
  User ||--o{ RoomMember : joins
  Room ||--o{ RoomMember : contains
  Room ||--o{ RoomRule : defines
  Room ||--o{ Post : hosts
  Room ||--o{ Event : organizes
  User ||--o{ Post : writes
  Post ||--o{ PostMedia : attaches
  Post ||--o{ PostTag : tags
  Post ||--o{ Reaction : receives
  User ||--o{ Reaction : gives
  Post ||--o{ Comment : has
  User ||--o{ Comment : writes
  Comment ||--o{ CommentLike : receives
  User ||--o{ CommentLike : likes
  Post ||--o{ Bookmark : saved_in
  User ||--o{ Bookmark : bookmarks
  User ||--o{ Friendship : requests
  User ||--o{ Friendship : receives
  User ||--o{ Block : blocks
  User ||--o{ Block : blocked_by
  User ||--o{ Conversation : participant_a
  User ||--o{ Conversation : participant_b
  Conversation ||--o{ Message : contains
  User ||--o{ Message : sends
  User ||--o{ Event : organizes
  Event ||--o{ EventAttendee : attends
  User ||--o{ EventAttendee : joins_event
  User ||--o{ Notification : receives
  User ||--o{ Report : files

  User {
    char36 id PK
    varchar email UK
    varchar passwordHash
    datetime lastLoginAt
    datetime createdAt
    datetime updatedAt
  }

  Profile {
    char36 id PK
    char36 userId FK
    varchar username UK
    varchar bio
    varchar city
    varchar ageRange
    varchar avatarUrl
    boolean showCondition
    boolean showCity
    boolean isPrivate
  }

  ProfileCondition {
    char36 id PK
    char36 userId FK
    enum condition
  }

  UserSettings {
    char36 id PK
    char36 userId FK
    boolean notifSupport
    boolean notifFriend
    boolean notifEvent
    boolean notifOther
    enum whoCanFriendRequest
    enum whoCanMessage
  }

  PasswordResetToken {
    char36 id PK
    char36 userId FK
    varchar tokenHash UK
    datetime expiresAt
    datetime usedAt
  }

  Room {
    char36 id PK
    varchar name
    varchar slug UK
    text description
    enum category
    varchar coverUrl
    char36 pinnedPostId
  }

  RoomRule {
    char36 id PK
    char36 roomId FK
    int order
    varchar title
    text body
  }

  RoomMember {
    char36 id PK
    char36 roomId FK
    char36 userId FK
    enum role
    boolean notifyEnabled
    datetime lastReadAt
    datetime joinedAt
  }

  Post {
    char36 id PK
    char36 authorId FK
    char36 roomId FK
    enum kind
    text content
    boolean isAnonymous
    boolean isPinned
    datetime deletedAt
  }

  PostMedia {
    char36 id PK
    char36 postId FK
    enum type
    varchar url
    int durationSec
    int order
  }

  PostTag {
    char36 id PK
    char36 postId FK
    varchar tag
  }

  Reaction {
    char36 id PK
    char36 postId FK
    char36 userId FK
    enum type
  }

  Comment {
    char36 id PK
    char36 postId FK
    char36 authorId FK
    enum kind
    text content
    datetime deletedAt
  }

  CommentLike {
    char36 id PK
    char36 commentId FK
    char36 userId FK
  }

  Bookmark {
    char36 id PK
    char36 postId FK
    char36 userId FK
  }

  Friendship {
    char36 id PK
    char36 requesterId FK
    char36 addresseeId FK
    varchar pairKey UK
    enum status
  }

  Block {
    char36 id PK
    char36 blockerId FK
    char36 blockedId FK
  }

  Conversation {
    char36 id PK
    char36 userAId FK
    char36 userBId FK
  }

  Message {
    char36 id PK
    char36 conversationId FK
    char36 senderId FK
    enum type
    text content
    varchar imageUrl
    datetime readAt
  }

  Event {
    char36 id PK
    char36 roomId FK
    char36 organizerId FK
    varchar title
    text description
    datetime startAt
    varchar locationName
    varchar locationUrl
    boolean isOnline
    varchar coverUrl
  }

  EventAttendee {
    char36 id PK
    char36 eventId FK
    char36 userId FK
  }

  Notification {
    char36 id PK
    char36 userId FK
    enum type
    char36 actorId FK
    char36 postId FK
    char36 roomId FK
    char36 eventId FK
    char36 friendshipId FK
    datetime readAt
  }

  Report {
    char36 id PK
    char36 reporterId FK
    enum targetType
    char36 targetId
    enum reason
    text detail
    enum status
  }
```
