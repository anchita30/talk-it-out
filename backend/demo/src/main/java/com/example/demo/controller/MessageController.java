package com.example.demo.controller;

import com.example.demo.model.Message;
import com.example.demo.service.MessageService;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/message")
public class MessageController {

    private MessageService messageService;

    public MessageController(MessageService messageService) {
        this.messageService = messageService;
    }

    // Send a message
    @GetMapping("/send")
    public Message sendMessage(
        @RequestParam UUID conversationId,
        @RequestParam UUID senderId,
        @RequestParam String content
    ) {
        return messageService.sendMessage(conversationId, senderId, content);
    }

    // Get all messages in a conversation
    @GetMapping("/all")
    public List<Message> getMessages(
        @RequestParam UUID conversationId
    ) {
        return messageService.getMessages(conversationId);
    }

    // Get last N messages — for ADHD summary feature
    @GetMapping("/last")
    public List<Message> getLastMessages(
        @RequestParam UUID conversationId,
        @RequestParam int count
    ) {
        return messageService.getLastMessages(conversationId, count);
    }

}