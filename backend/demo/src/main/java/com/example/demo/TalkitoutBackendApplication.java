package com.example.demo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class TalkitoutBackendApplication {

	public static void main(String[] args) {
		SpringApplication.run(TalkitoutBackendApplication.class, args);
	}

}
