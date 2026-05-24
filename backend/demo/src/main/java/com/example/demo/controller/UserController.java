package com.example.demo.controller;

import com.example.demo.model.User;
import com.example.demo.service.ConversationService;
import com.example.demo.service.UserService;

import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;
import com.example.demo.model.Intent;
import com.example.demo.model.Mood;
import com.example.demo.service.ConversationService;
@RestController

@RequestMapping("/user")

public class UserController {

private UserService service;
private ConversationService conversationService;

public UserController(
    UserService service,
    ConversationService conversationService
) {
    this.service = service;
    this.conversationService = conversationService;
}

@GetMapping("/anonymous")

public User createUser(){

return service.createUser();

}

@GetMapping("/all")

public List<User> getUsers(){

return service.getAllUsers();

}
@GetMapping("/addInterest")

public User addInterest(

@RequestParam UUID id,

@RequestParam String interest

){

return service.addInterest(id,interest);

}

@GetMapping("/setIntent")
public User setIntent(
    @RequestParam UUID id,
    @RequestParam Intent intent
) {
    return service.setIntent(id, intent);
}

@GetMapping("/setMood")
public User setMood(
    @RequestParam UUID id,
    @RequestParam Mood mood
) {
    return service.setMood(id, mood);
}

// Smart match — finds best compatible stranger
@GetMapping("/match")
public User findMatch(@RequestParam UUID userId) {
    return service.findMatch(userId);
}

// Rate after conversation ends
// wouldTalkAgain = true gives +1 token
@GetMapping("/rate")
public User rateUser(
    @RequestParam UUID raterId,
    @RequestParam UUID ratedId,
    @RequestParam boolean wouldTalkAgain
) {
    return service.rateUser(raterId, ratedId, wouldTalkAgain);
}

// Report a user
@GetMapping("/report")
public User reportUser(
    @RequestParam UUID reporterId,
    @RequestParam UUID reportedId
) {
    return service.reportUser(reporterId, reportedId);
}
// Block a user
@GetMapping("/block")
public User blockUser(
    @RequestParam UUID blockerId,
    @RequestParam UUID blockedId
) {
    conversationService.handleBlock(blockerId, blockedId);
    return service.findUserById(blockerId);
}

}