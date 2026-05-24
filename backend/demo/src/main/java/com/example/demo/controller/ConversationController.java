package com.example.demo.controller;

import com.example.demo.model.Conversation;
import com.example.demo.service.ConversationService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/conversation")
public class ConversationController {

    private ConversationService conversationService;

    public ConversationController(ConversationService conversationService) {
        this.conversationService = conversationService;
    }

    // Create a conversation between two users
    @GetMapping("/create")
    public Conversation createConversation(
        @RequestParam UUID userAId,
        @RequestParam UUID userBId
    ) {
        return conversationService.createConversation(userAId, userBId);
    }

    // Activate a matched conversation
    @GetMapping("/activate")
    public Conversation activateConversation(
        @RequestParam UUID conversationId
    ) {
        return conversationService.activateConversation(conversationId);
    }

    // Pause an active conversation
    @GetMapping("/pause")
    public Conversation pauseConversation(
        @RequestParam UUID conversationId
    ) {
        return conversationService.pauseConversation(conversationId);
    }

    // Resume a paused conversation
    @GetMapping("/resume")
    public Conversation resumeConversation(
        @RequestParam UUID conversationId
    ) {
        return conversationService.resumeConversation(conversationId);
    }

    // End a conversation
    @GetMapping("/end")
    public Conversation endConversation(
        @RequestParam UUID conversationId
    ) {
        return conversationService.endConversation(conversationId);
    }

    // Get all conversations for a user
    @GetMapping("/user")
    public List<Conversation> getConversationsForUser(
        @RequestParam UUID userId
    ) {
        return conversationService.getConversationsForUser(userId);
    }

    // Get all conversations — for testing only
    @GetMapping("/all")
    public List<Conversation> getAllConversations() {
        return conversationService.getAllConversations();
    }

    @GetMapping("/setDuration")
public Conversation setDuration(
    @RequestParam UUID conversationId,
    @RequestParam int minutes
) {
    return conversationService.setDuration(conversationId, minutes);
}

}