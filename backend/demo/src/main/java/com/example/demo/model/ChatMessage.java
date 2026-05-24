package com.example.demo.model;

import java.util.UUID;

public class ChatMessage {

    private UUID conversationId;
    private UUID senderId;
    private String content;

    // Default constructor required for JSON conversion
    public ChatMessage() {}

    public ChatMessage(UUID conversationId, UUID senderId, String content) {
        this.conversationId = conversationId;
        this.senderId = senderId;
        this.content = content;
    }

    public UUID getConversationId() { return conversationId; }
    public void setConversationId(UUID conversationId) {
        this.conversationId = conversationId;
    }

    public UUID getSenderId() { return senderId; }
    public void setSenderId(UUID senderId) {
        this.senderId = senderId;
    }

    public String getContent() { return content; }
    public void setContent(String content) {
        this.content = content;
    }

}