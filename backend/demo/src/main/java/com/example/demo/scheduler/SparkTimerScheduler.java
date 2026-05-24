package com.example.demo.scheduler;

import com.example.demo.model.Conversation;
import com.example.demo.model.ConversationStatus;
import com.example.demo.model.Intent;
import com.example.demo.service.ConversationService;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;
import java.util.List;

@Component
public class SparkTimerScheduler {

    private ConversationService conversationService;

    public SparkTimerScheduler(ConversationService conversationService) {
        this.conversationService = conversationService;
    }

    // Runs every 60 seconds
    // Checks if any SPARK conversation has run out of time
    @Scheduled(fixedRate = 60000)
    public void checkSparkTimers() {

        List<Conversation> allConversations =
            conversationService.getAllConversations();

        for (Conversation c : allConversations) {

            // Only check SPARK conversations
            if (c.getIntent() != Intent.SPARK) continue;

            // Only check ACTIVE conversations
            if (c.getStatus() != ConversationStatus.ACTIVE) continue;

            // Skip if timer never started
            if (c.getTimerStartedAt() == null) continue;

            // Skip if already marked times up
            if (c.isTimesUp()) continue;

            // How many minutes have passed since timer started
            long minutesPassed = ChronoUnit.MINUTES.between(
                c.getTimerStartedAt(),
                LocalDateTime.now()
            );

            // Get the duration the user picked (10, 15, or 30 mins)
            int duration = c.getDurationMinutes() != null
                ? c.getDurationMinutes()
                : 15; // default 15 mins

            // Time is up!
            if (minutesPassed >= duration) {
                c.setStatus(ConversationStatus.ENDED);
                c.setTimesUp(true);
                conversationService.saveConversation(c);
                System.out.println(
                    "SPARK conversation ended: " + c.getId()
                );
            }

        }

    }

}
