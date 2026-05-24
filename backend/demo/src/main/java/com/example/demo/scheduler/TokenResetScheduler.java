package com.example.demo.scheduler;

import com.example.demo.model.User;
import com.example.demo.repository.UserRepository;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
public class TokenResetScheduler {

    private UserRepository userRepository;

    public TokenResetScheduler(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    // Runs every day at midnight
    // cron = second, minute, hour, day, month, weekday
    // "0 0 0 * * *" means 00:00:00 every day
    @Scheduled(cron = "0 0 0 * * *")
    public void resetDailyTokens() {

        List<User> allUsers = userRepository.findAll();

        for (User user : allUsers) {
            user.setDailyTokens(5);
            userRepository.save(user);
        }

        System.out.println(
            "Midnight token reset complete. " +
            allUsers.size() + " users reset to 5 tokens."
        );

    }

}