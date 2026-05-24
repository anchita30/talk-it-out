package com.example.demo.repository;

import com.example.demo.model.Conversation;
import com.example.demo.model.ConversationStatus;
import com.example.demo.model.Intent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface ConversationRepository 
    extends JpaRepository<Conversation, UUID> {

    // Find all conversations for a user
    List<Conversation> findByUserAIdOrUserBId(
        UUID userAId, 
        UUID userBId
    );

    // Find active conversations for a user
    List<Conversation> findByUserAIdOrUserBIdAndStatus(
        UUID userAId,
        UUID userBId,
        ConversationStatus status
    );

    // Find all active SPARK conversations
    // Used by the timer scheduler
    List<Conversation> findByIntentAndStatus(
        Intent intent,
        ConversationStatus status
    );

}