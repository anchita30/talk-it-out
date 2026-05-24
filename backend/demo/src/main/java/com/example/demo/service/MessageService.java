package com.example.demo.service;

import com.example.demo.model.Conversation;
import com.example.demo.model.ConversationStatus;
import com.example.demo.model.Message;
import com.example.demo.repository.MessageRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class MessageService {

    // Real database instead of ArrayList
    private MessageRepository messageRepository;
private ConversationService conversationService;
private EncryptionService encryptionService;

public MessageService(
    MessageRepository messageRepository,
    ConversationService conversationService,
    EncryptionService encryptionService
) {
    this.messageRepository = messageRepository;
    this.conversationService = conversationService;
    this.encryptionService = encryptionService;
}
    // ─────────────────────────────────────────
    // SEND a message
    // ─────────────────────────────────────────
    public Message sendMessage(
        UUID conversationId,
        UUID senderId,
        String content
    ) {

        Conversation conversation = conversationService
            .findConversation(conversationId);

        if (conversation == null) {
            throw new RuntimeException("Conversation not found");
        }

        if (conversation.getStatus() != ConversationStatus.ACTIVE) {
            throw new RuntimeException(
                "Conversation is not active. " +
                "Current status: " + conversation.getStatus()
            );
        }

        boolean isPartOfConversation =
            conversation.getUserAId().equals(senderId) ||
            conversation.getUserBId().equals(senderId);

        if (!isPartOfConversation) {
            throw new RuntimeException(
                "You are not part of this conversation"
            );
        }

        if (content == null || content.trim().isEmpty()) {
            throw new RuntimeException("Message cannot be empty");
        }

        // Save message to PostgreSQL
       // Encrypt message before saving to database
        String encryptedContent = encryptionService.encrypt(content);
        Message message = new Message(conversationId, senderId, encryptedContent);
        messageRepository.save(message);

        // Return plain content to clients while keeping encrypted content in DB.
        message.setContent(content.trim());

        // Update last activity time
        conversation.setLastActivityAt(LocalDateTime.now());
        conversationService.saveConversation(conversation);
        return message;
    }

    // ─────────────────────────────────────────
    // GET all messages in a conversation
    // ─────────────────────────────────────────
    public List<Message> getMessages(UUID conversationId) {
    List<Message> messages = messageRepository
        .findByConversationIdOrderBySentAtAsc(conversationId);

    // Decrypt each message before sending to Flutter app
    for (Message m : messages) {
        m.setContent(encryptionService.decrypt(m.getContent()));
    }

    return messages;
}

    // ─────────────────────────────────────────
    // GET last N messages
    // Used for ADHD/Spark summary feature
    // ─────────────────────────────────────────
    public List<Message> getLastMessages(UUID conversationId, int count) {

        List<Message> allMessages = getMessages(conversationId);

        if (allMessages.size() <= count) {
            return allMessages;
        }

        return allMessages.subList(
            allMessages.size() - count,
            allMessages.size()
        );
    }

}