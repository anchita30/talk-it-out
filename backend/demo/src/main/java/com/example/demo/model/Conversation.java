package com.example.demo.model;

import jakarta.persistence.*;
import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "conversations")
public class Conversation {

    @Id
    private UUID id;

    private UUID userAId;
    private UUID userBId;

    @Enumerated(EnumType.STRING)
    private Intent intent;

    @Enumerated(EnumType.STRING)
    private ConversationStatus status;

    private LocalDateTime createdAt;
    private LocalDateTime lastActivityAt;
    private String conversationSummary;
    private Integer durationMinutes;
    private LocalDateTime timerStartedAt;
    private boolean timesUp;

    // Default constructor required by JPA
    public Conversation() {}

    public Conversation(UUID userAId, UUID userBId, Intent intent) {
        this.id = UUID.randomUUID();
        this.userAId = userAId;
        this.userBId = userBId;
        this.intent = intent;
        this.status = ConversationStatus.MATCHED;
        this.createdAt = LocalDateTime.now();
        this.lastActivityAt = LocalDateTime.now();
        this.conversationSummary = "";
        this.timesUp = false;

        if (intent == Intent.SPARK) {
            this.durationMinutes = 15;
        }
    }

    // Getters and Setters
    public UUID getId() { return id; }

    public UUID getUserAId() { return userAId; }

    public UUID getUserBId() { return userBId; }

    public Intent getIntent() { return intent; }

    public ConversationStatus getStatus() { return status; }

    public void setStatus(ConversationStatus status) {
        this.status = status;
    }

    public LocalDateTime getCreatedAt() { return createdAt; }

    public LocalDateTime getLastActivityAt() { return lastActivityAt; }

    public void setLastActivityAt(LocalDateTime time) {
        this.lastActivityAt = time;
    }

    public String getConversationSummary() { return conversationSummary; }

    public void setConversationSummary(String summary) {
        this.conversationSummary = summary;
    }

    public Integer getDurationMinutes() { return durationMinutes; }

    public void setDurationMinutes(Integer minutes) {
        this.durationMinutes = minutes;
    }

    public LocalDateTime getTimerStartedAt() { return timerStartedAt; }

    public void setTimerStartedAt(LocalDateTime timerStartedAt) {
        this.timerStartedAt = timerStartedAt;
    }

    public boolean isTimesUp() { return timesUp; }

    public void setTimesUp(boolean timesUp) {
        this.timesUp = timesUp;
    }

}