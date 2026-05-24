package com.example.demo.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;

@Configuration
@EnableWebSocketMessageBroker
public class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

    @Override
    public void configureMessageBroker(MessageBrokerRegistry config) {

        // Messages prefixed with /topic will be
        // broadcast to all subscribers
        // Example: /topic/conversation/123
        // All users in that conversation get the message
        config.enableSimpleBroker("/topic");

        // Messages prefixed with /app come from the client
        // Example: /app/chat
        config.setApplicationDestinationPrefixes("/app");

    }

    @Override
    public void registerStompEndpoints(StompEndpointRegistry registry) {

        // This is the URL Flutter app will connect to
        registry.addEndpoint("/ws")
                .setAllowedOriginPatterns("*");

    }

}