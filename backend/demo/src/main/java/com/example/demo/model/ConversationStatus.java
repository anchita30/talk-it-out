package com.example.demo.model;

public enum ConversationStatus {

    MATCHED,    // Two users paired, chat not started yet
    ACTIVE,     // Currently chatting
    PAUSED,     // User paused — safe to resume (Spark feature)
    ENDED       // Conversation is over

}