package com.example.demo.controller;

import com.example.demo.model.ChatMessage;
import com.example.demo.service.MessageService;
import org.springframework.messaging.handler.annotation.MessageMapping;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Controller;

@Controller
public class ChatController {

    private final MessageService messageService;
    private final SimpMessagingTemplate messagingTemplate;

    public ChatController(
        MessageService messageService,
        SimpMessagingTemplate messagingTemplate
    ) {
        this.messageService = messageService;
        this.messagingTemplate = messagingTemplate;
    }

    // When Flutter app sends a message to /app/chat
    // This method handles it and broadcasts to
    // /topic/conversation/{conversationId}
    // So both users in the conversation get it instantly
    @MessageMapping("/chat")
    public void sendMessage(ChatMessage chatMessage) {

        // Save to database
        var savedMessage = messageService.sendMessage(
            chatMessage.getConversationId(),
            chatMessage.getSenderId(),
            chatMessage.getContent()
        );

        ChatMessage outbound = new ChatMessage(
            savedMessage.getConversationId(),
            savedMessage.getSenderId(),
            savedMessage.getContent()
        );

        // Broadcast to both users in the conversation.
        messagingTemplate.convertAndSend(
            "/topic/conversation/" + chatMessage.getConversationId(),
            outbound
        );

    }

}