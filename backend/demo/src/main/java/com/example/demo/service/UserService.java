package com.example.demo.service;

import com.example.demo.model.Intent;
import com.example.demo.model.Mood;
import com.example.demo.model.User;
import com.example.demo.repository.UserRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.UUID;

@Service
public class UserService {

    // Instead of ArrayList, we now use the real database
private UserRepository userRepository;

public UserService(UserRepository userRepository) {
    this.userRepository = userRepository;
}

    // ─────────────────────────────────────────
    // CREATE anonymous user
    // ─────────────────────────────────────────
    public User createUser() {
        User user = new User();
        // save() stores the user in PostgreSQL
        return userRepository.save(user);
    }

    // ─────────────────────────────────────────
    // GET all users
    // ─────────────────────────────────────────
    public List<User> getAllUsers() {
        // findAll() gets all users from PostgreSQL
        return userRepository.findAll();
    }

    // ─────────────────────────────────────────
    // SET intent
    // ─────────────────────────────────────────
 public User setIntent(UUID id, Intent intent) {
    User user = findUserById(id);
    if (user == null) {
        throw new RuntimeException("User not found");
    }
    user.setIntent(intent);
    return userRepository.save(user);
}

    // ─────────────────────────────────────────
    // ADD interest
    // ─────────────────────────────────────────
   public User addInterest(UUID id, String interest) {
    User user = findUserById(id);
    if (user == null) {
        throw new RuntimeException("User not found");
    }
    user.getInterests().add(interest);
    return userRepository.save(user);
}

    // ─────────────────────────────────────────
    // SET mood
    // ─────────────────────────────────────────
  public User setMood(UUID id, Mood mood) {
    User user = findUserById(id);
    if (user == null) {
        throw new RuntimeException("User not found");
    }
    user.setMood(mood);
    return userRepository.save(user);
}

    // ─────────────────────────────────────────
    // SMART MATCH
    // ─────────────────────────────────────────
    public User findMatch(UUID userId) {

        User currentUser = findUserById(userId);
        if (currentUser == null) {
            throw new RuntimeException("User not found");
        }

        if (currentUser.getDailyTokens() <= 0) {
            throw new RuntimeException(
                "No tokens left today. Tokens reset at midnight."
            );
        }

        User bestMatch = null;
        int bestScore = -1;

        for (User candidate : userRepository.findAll()) {

            if (candidate.getId().equals(userId)) continue;

            if (!candidate.getIntent().equals(currentUser.getIntent())) {
                continue;
            }

            if (candidate.getDailyTokens() <= 0) continue;
            // Skip blocked users
            if (isBlocked(userId, candidate.getId())) continue;

            // Skip users who have blocked the current user
            if (isBlocked(candidate.getId(), userId)) continue;

            int score = calculateScore(currentUser, candidate);

            if (score > bestScore) {
                bestScore = score;
                bestMatch = candidate;
            }
        }

        if (bestMatch == null) {
            throw new RuntimeException(
                "No match found right now. Try again soon."
            );
        }

        currentUser.setDailyTokens(currentUser.getDailyTokens() - 1);
        bestMatch.setDailyTokens(bestMatch.getDailyTokens() - 1);

        userRepository.save(currentUser);
        userRepository.save(bestMatch);

        return bestMatch;
    }

    // ─────────────────────────────────────────
    // RATE a user after conversation
    // ─────────────────────────────────────────
    public User rateUser(UUID raterId, UUID ratedId, boolean wouldTalkAgain) {

        User rater = findUserById(raterId);
        User rated = findUserById(ratedId);

        if (rater == null || rated == null) {
            throw new RuntimeException("User not found");
        }

        if (wouldTalkAgain) {
            rated.setDailyTokens(rated.getDailyTokens() + 1);
            rated.setTotalRating(rated.getTotalRating() + 1);
            userRepository.save(rated);
        }

        return rated;
    }

    // ─────────────────────────────────────────
    // REPORT a user
    // ─────────────────────────────────────────
    public User reportUser(UUID reporterId, UUID reportedId) {

        User reporter = findUserById(reporterId);
        User reported = findUserById(reportedId);

        if (reporter == null || reported == null) {
            throw new RuntimeException("User not found");
        }

        if (reporter.getDailyTokens() > 0) {
            reporter.setDailyTokens(reporter.getDailyTokens() - 1);
            userRepository.save(reporter);
        }

        return reported;
    }

    // ─────────────────────────────────────────
    // SCORE CALCULATOR
    // ─────────────────────────────────────────
    private int calculateScore(User a, User b) {

        int score = 0;

        for (String interest : a.getInterests()) {
            if (b.getInterests().contains(interest)) {
                score += 10;
            }
        }

        if (areMoodsCompatible(a.getIntent(), a.getMood(), b.getMood())) {
            score += 20;
        }

        return score;
    }

    // ─────────────────────────────────────────
    // MOOD COMPATIBILITY
    // ─────────────────────────────────────────
    private boolean areMoodsCompatible(
        Intent intent, Mood moodA, Mood moodB
    ) {
        switch (intent) {
            case DATING:
                return (moodA == Mood.HAPPY || moodA == Mood.EXCITED) &&
                       (moodB == Mood.HAPPY || moodB == Mood.EXCITED);
            case SOUL_TALK:
                return moodA == Mood.CURIOUS && moodB == Mood.CURIOUS;
            case THREE_AM_THOUGHTS:
                return isLowMood(moodA) && isLowMood(moodB);
            case VENT_MODE:
                return isStressedMood(moodA) && isStressedMood(moodB);
            case FRIENDS:
                return isPositiveMood(moodA) && isPositiveMood(moodB);
            case SPARK:
                return true;
            default:
                return false;
        }
    }

    private boolean isLowMood(Mood mood) {
        return mood == Mood.SAD ||
               mood == Mood.LONELY ||
               mood == Mood.DEPRESSED;
    }

    private boolean isStressedMood(Mood mood) {
        return mood == Mood.STRESSED ||
               mood == Mood.ANXIOUS ||
               mood == Mood.BURNT_OUT;
    }

    private boolean isPositiveMood(Mood mood) {
        return mood == Mood.HAPPY ||
               mood == Mood.EXCITED ||
               mood == Mood.CURIOUS;
    }

    // ─────────────────────────────────────────
    // HELPER — find user by ID
    // ─────────────────────────────────────────
    public User findUserById(UUID id) {
        return userRepository.findById(id).orElse(null);
    }

    // ─────────────────────────────────────────
// BLOCK a user
// Blocked user can never be matched again
// They never know they were blocked
// ─────────────────────────────────────────
public User blockUser(UUID blockerId, UUID blockedId) {

    User blocker = findUserById(blockerId);
    User blocked = findUserById(blockedId);

    if (blocker == null || blocked == null) {
        throw new RuntimeException("User not found");
    }

    if (blockerId.equals(blockedId)) {
        throw new RuntimeException("You cannot block yourself");
    }

    if (blocker.getBlockedUsers() == null) {
        blocker.setBlockedUsers(new java.util.ArrayList<>());
    }

    if (blocker.getBlockedUsers().contains(blockedId)) {
        throw new RuntimeException("User already blocked");
    }

    blocker.getBlockedUsers().add(blockedId);
    userRepository.save(blocker);

    return blocker;
}

// ─────────────────────────────────────────
// CHECK if a user is blocked
// Used during matching to skip blocked users
// ─────────────────────────────────────────
public boolean isBlocked(UUID blockerId, UUID blockedId) {
    User blocker = findUserById(blockerId);
    if (blocker == null) return false;
    if (blocker.getBlockedUsers() == null) return false;
    return blocker.getBlockedUsers().contains(blockedId);
}

}