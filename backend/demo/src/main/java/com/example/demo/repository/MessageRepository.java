package com.example.demo.repository;

import com.example.demo.model.Message;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface MessageRepository 
    extends JpaRepository<Message, UUID> {

    // Find all messages in a conversation
    // Ordered by time — oldest first
    List<Message> findByConversationIdOrderBySentAtAsc(
        UUID conversationId
    );

}
