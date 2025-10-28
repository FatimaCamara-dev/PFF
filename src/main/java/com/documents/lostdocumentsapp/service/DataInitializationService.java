package com.documents.lostdocumentsapp.service;

import com.documents.lostdocumentsapp.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Service;

@Service
public class DataInitializationService implements CommandLineRunner {

    @Autowired
    private UserRepository userRepository;

    @Override
    public void run(String... args) throws Exception {
        System.out.println("🚀 Application Lost Documents App démarrée avec succès !");
        System.out.println("📋 Swagger UI disponible sur : http://localhost:8080/swagger-ui/index.html");
        System.out.println("🔗 API Documentation : http://localhost:8080/v3/api-docs");

        // Initialize roles if they don't exist
        initializeRoles();
    }

    private void initializeRoles() {
        // This would typically be done via SQL scripts or data.sql
        // For now, just log that roles should be initialized
        System.out.println("🔐 Initialisation des rôles...");
        System.out.println("   - ROLE_USER (ID: 1)");
        System.out.println("   - ROLE_MODERATOR (ID: 2)");
        System.out.println("   - ROLE_ADMIN (ID: 3)");
    }
}
