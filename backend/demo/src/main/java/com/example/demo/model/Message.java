package com.example.demo.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "messages")
public class Message {

    @Id
    private UUID id;

    private UUID conversationId;
    private UUID senderId;
    private String content;
    private LocalDateTime sentAt;

    // Default constructor required by JPA
    public Message() {}

    public Message(UUID conversationId, UUID senderId, String content) {
        this.id = UUID.randomUUID();
        this.conversationId = conversationId;
        this.senderId = senderId;
        this.content = content;
        this.sentAt = LocalDateTime.now();
    }

    // Getters
    public UUID getId() { return id; }

    public UUID getConversationId() { return conversationId; }

    public UUID getSenderId() { return senderId; }

    public String getContent() { return content; }

    public LocalDateTime getSentAt() { return sentAt; }

    public void setContent(String content) {
    this.content = content;
}
    // Setters (if needed)
}