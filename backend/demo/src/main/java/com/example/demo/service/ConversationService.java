package com.example.demo.service;

import com.example.demo.model.Conversation;
import com.example.demo.model.ConversationStatus;
import com.example.demo.model.Intent;
import com.example.demo.repository.ConversationRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class ConversationService {

    // Real database instead of ArrayList
    private ConversationRepository conversationRepository;
    private UserService userService;

    public ConversationService(
        ConversationRepository conversationRepository,
        UserService userService
    ) {
        this.conversationRepository = conversationRepository;
        this.userService = userService;
    }

    // ─────────────────────────────────────────
    // CREATE conversation
    // ─────────────────────────────────────────
    public Conversation createConversation(UUID userAId, UUID userBId) {

        var userA = userService.findUserById(userAId);
        var userB = userService.findUserById(userBId);

        if (userA == null || userB == null) {
            throw new RuntimeException("One or both users not found");
        }

        if (!userA.getIntent().equals(userB.getIntent())) {
            throw new RuntimeException("Users have different intents");
        }

        if (isUserInActiveConversation(userAId) ||
            isUserInActiveConversation(userBId)) {
            throw new RuntimeException(
                "One or both users are already in a conversation"
            );
        }

        Conversation conversation = new Conversation(
            userAId,
            userBId,
            userA.getIntent()
        );

        return conversationRepository.save(conversation);
    }

    // ─────────────────────────────────────────
    // ACTIVATE conversation
    // ─────────────────────────────────────────
    public Conversation activateConversation(UUID conversationId) {

        Conversation conversation = findConversation(conversationId);

        if (conversation == null) {
            throw new RuntimeException("Conversation not found");
        }

        if (conversation.getStatus() != ConversationStatus.MATCHED) {
            throw new RuntimeException(
                "Conversation is not in MATCHED state"
            );
        }

        conversation.setStatus(ConversationStatus.ACTIVE);
        conversation.setLastActivityAt(LocalDateTime.now());

        if (conversation.getIntent() == Intent.SPARK) {
            conversation.setTimerStartedAt(LocalDateTime.now());
            conversation.setTimesUp(false);
        }

        return conversationRepository.save(conversation);
    }

    // ─────────────────────────────────────────
    // PAUSE conversation
    // ─────────────────────────────────────────
    public Conversation pauseConversation(UUID conversationId) {

        Conversation conversation = findConversation(conversationId);

        if (conversation == null) {
            throw new RuntimeException("Conversation not found");
        }

        if (conversation.getStatus() != ConversationStatus.ACTIVE) {
            throw new RuntimeException(
                "Can only pause an active conversation"
            );
        }

        conversation.setStatus(ConversationStatus.PAUSED);
        return conversationRepository.save(conversation);
    }

    // ─────────────────────────────────────────
    // RESUME conversation
    // ─────────────────────────────────────────
    public Conversation resumeConversation(UUID conversationId) {

        Conversation conversation = findConversation(conversationId);

        if (conversation == null) {
            throw new RuntimeException("Conversation not found");
        }

        if (conversation.getStatus() != ConversationStatus.PAUSED) {
            throw new RuntimeException(
                "Can only resume a paused conversation"
            );
        }

        conversation.setStatus(ConversationStatus.ACTIVE);
        conversation.setLastActivityAt(LocalDateTime.now());
        return conversationRepository.save(conversation);
    }

    // ─────────────────────────────────────────
    // END conversation
    // ─────────────────────────────────────────
    public Conversation endConversation(UUID conversationId) {

        Conversation conversation = findConversation(conversationId);

        if (conversation == null) {
            throw new RuntimeException("Conversation not found");
        }

        conversation.setStatus(ConversationStatus.ENDED);
        return conversationRepository.save(conversation);
    }

    // ─────────────────────────────────────────
    // SET duration for SPARK
    // ─────────────────────────────────────────
    public Conversation setDuration(UUID conversationId, int minutes) {

        Conversation conversation = findConversation(conversationId);

        if (conversation == null) {
            throw new RuntimeException("Conversation not found");
        }

        if (conversation.getIntent() != Intent.SPARK) {
            throw new RuntimeException(
                "Duration can only be set for SPARK conversations"
            );
        }

        if (minutes != 10 && minutes != 15 && minutes != 30) {
            throw new RuntimeException(
                "Duration must be 10, 15, or 30 minutes"
            );
        }

        conversation.setDurationMinutes(minutes);
        return conversationRepository.save(conversation);
    }

    // ─────────────────────────────────────────
    // GET conversations for a user
    // ─────────────────────────────────────────
    public List<Conversation> getConversationsForUser(UUID userId) {
        return conversationRepository
            .findByUserAIdOrUserBId(userId, userId);
    }

    // ─────────────────────────────────────────
    // GET all conversations
    // ─────────────────────────────────────────
    public List<Conversation> getAllConversations() {
        return conversationRepository.findAll();
    }

    // ─────────────────────────────────────────
    // HELPER — find conversation by ID
    // ─────────────────────────────────────────
    public Conversation findConversation(UUID id) {
        return conversationRepository.findById(id).orElse(null);
    }

    // ─────────────────────────────────────────
    // HELPER — check if user is already chatting
    // ─────────────────────────────────────────
    private boolean isUserInActiveConversation(UUID userId) {
        List<Conversation> conversations = conversationRepository
            .findByUserAIdOrUserBId(userId, userId);

        for (Conversation c : conversations) {
            if (c.getStatus() == ConversationStatus.ACTIVE ||
                c.getStatus() == ConversationStatus.MATCHED) {
                return true;
            }
        }
        return false;
    }



// ─────────────────────────────────────────
// BLOCK — ends all conversations between
// two users when one blocks the other
// Called from ConversationController
// ─────────────────────────────────────────
public void handleBlock(UUID blockerId, UUID blockedId) {

    // First block the user via UserService
    userService.blockUser(blockerId, blockedId);

    // Then end all active conversations between them
    List<Conversation> conversations = conversationRepository
        .findByUserAIdOrUserBId(blockerId, blockerId);

    for (Conversation c : conversations) {

        boolean involvesBothUsers =
            (c.getUserAId().equals(blockerId) && 
             c.getUserBId().equals(blockedId)) ||
            (c.getUserAId().equals(blockedId) && 
             c.getUserBId().equals(blockerId));

        boolean isActive =
            c.getStatus() == ConversationStatus.ACTIVE ||
            c.getStatus() == ConversationStatus.MATCHED ||
            c.getStatus() == ConversationStatus.PAUSED;

        if (involvesBothUsers && isActive) {
            c.setStatus(ConversationStatus.ENDED);
            conversationRepository.save(c);
        }
    }
}
public Conversation saveConversation(Conversation conversation) {
    return conversationRepository.save(conversation);
}
}