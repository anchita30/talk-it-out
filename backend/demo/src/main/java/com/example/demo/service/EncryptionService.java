package com.example.demo.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Cipher;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.util.Base64;

@Service
public class EncryptionService {

    // Secret key loaded from application.properties
    @Value("${encryption.secret.key}")
    private String secretKey;

    // AES requires exactly 16, 24 or 32 byte key
    // We take first 32 characters of our key
    private SecretKey getKey() {
        byte[] keyBytes = new byte[32];
        byte[] keyData = secretKey.getBytes();
        System.arraycopy(keyData, 0, keyBytes, 0,
            Math.min(keyData.length, keyBytes.length));
        return new SecretKeySpec(keyBytes, "AES");
    }

    // ─────────────────────────────────────────
    // ENCRYPT — converts plain text to
    // unreadable encrypted string
    // stored in database
    // ─────────────────────────────────────────
    public String encrypt(String plainText) {
        try {
            Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5Padding");
            cipher.init(Cipher.ENCRYPT_MODE, getKey());
            byte[] encrypted = cipher.doFinal(
                plainText.getBytes()
            );
            return Base64.getEncoder().encodeToString(encrypted);
        } catch (Exception e) {
            throw new RuntimeException("Encryption failed: "
                + e.getMessage());
        }
    }

    // ─────────────────────────────────────────
    // DECRYPT — converts encrypted string
    // back to readable plain text
    // used when fetching messages
    // ─────────────────────────────────────────
    public String decrypt(String encryptedText) {
        try {
            Cipher cipher = Cipher.getInstance("AES/ECB/PKCS5Padding");
            cipher.init(Cipher.DECRYPT_MODE, getKey());
            byte[] decoded = Base64.getDecoder().decode(encryptedText);
            return new String(cipher.doFinal(decoded));
        } catch (Exception e) {
            throw new RuntimeException("Decryption failed: "
                + e.getMessage());
        }
    }

}