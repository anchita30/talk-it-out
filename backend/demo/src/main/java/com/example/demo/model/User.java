package com.example.demo.model;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "users")
public class User {

    @Id
    private UUID id;

    private String anonymousName;

    @Enumerated(EnumType.STRING)
    private Intent intent;

    @ElementCollection
    @CollectionTable(
        name = "user_interests",
        joinColumns = @JoinColumn(name = "user_id")
    )
    @Column(name = "interest")
    private List<String> interests;

    @Enumerated(EnumType.STRING)
    private Mood mood;

    private int dailyTokens;
    private int totalRating;

    // List of user IDs this user has blocked
@ElementCollection
@CollectionTable(
    name = "user_blocks",
    joinColumns = @JoinColumn(name = "user_id")
)
@Column(name = "blocked_user_id")
private List<UUID> blockedUsers = new ArrayList<>();


    // Default constructor required by JPA
    public User() {
        this.id = UUID.randomUUID();

        String[] adjectives = {
            "Calm", "Silent", "Blue", "Happy",
            "Brave", "Kind", "Wise", "Gentle"
        };

        String[] nouns = {
            "Tiger", "River", "Fox", "Sky",
            "Ocean", "Mountain", "Star", "Cloud"
        };

        int a = (int)(Math.random() * adjectives.length);
        int n = (int)(Math.random() * nouns.length);
        int number = (int)(Math.random() * 100);

        this.anonymousName = adjectives[a] + nouns[n] + number;
        this.intent = Intent.UNKNOWN;
        this.mood = Mood.NEUTRAL;
        this.interests = new ArrayList<>();
        this.dailyTokens = 5;
        this.totalRating = 0;
    }

    // Getters and Setters
    public UUID getId() { return id; }

    public String getAnonymousName() { return anonymousName; }

    public Intent getIntent() { return intent; }

    public void setIntent(Intent intent) { this.intent = intent; }

    public List<String> getInterests() { return interests; }

    public void setInterests(List<String> interests) {
        this.interests = interests;
    }

    public Mood getMood() { return mood; }

    public void setMood(Mood mood) { this.mood = mood; }

    public int getDailyTokens() { return dailyTokens; }

    public void setDailyTokens(int dailyTokens) {
        this.dailyTokens = dailyTokens;
    }

    public int getTotalRating() { return totalRating; }

    public void setTotalRating(int totalRating) {
        this.totalRating = totalRating;
    }

public List<UUID> getBlockedUsers() { return blockedUsers; }

public void setBlockedUsers(List<UUID> blockedUsers) {
    this.blockedUsers = blockedUsers;
}

}