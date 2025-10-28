-- Script de création de la base de données pour Lost Documents App
-- Base de données MySQL

-- Créer la base de données
CREATE DATABASE IF NOT EXISTS lost_documents_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Utiliser la base de données
USE lost_documents_db;

-- Table des utilisateurs
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    profile_picture VARCHAR(255),
    auth_provider ENUM('LOCAL', 'GOOGLE', 'FACEBOOK') DEFAULT 'LOCAL',
    provider_id VARCHAR(100),
    is_active BOOLEAN DEFAULT TRUE,
    is_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_phone (phone),
    INDEX idx_auth_provider (auth_provider)
);

-- Table des rôles utilisateurs
CREATE TABLE IF NOT EXISTS user_roles (
    user_id BIGINT NOT NULL,
    roles ENUM('USER', 'ADMIN', 'MODERATOR') NOT NULL,
    PRIMARY KEY (user_id, roles),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Table des documents
CREATE TABLE IF NOT EXISTS documents (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    document_type ENUM('CARTE_IDENTITE', 'PASSEPORT', 'CARTE_GRISE', 'PERMIS_CONDUIRE', 
                      'DIPLOME', 'CERTIFICAT_NAISSANCE', 'CERTIFICAT_MARIAGE', 
                      'LIVRET_FAMILLE', 'CARTE_VITALE', 'AUTRE') NOT NULL,
    document_number VARCHAR(100) NOT NULL,
    holder_name VARCHAR(100) NOT NULL,
    holder_first_name VARCHAR(100),
    birth_date DATE,
    birth_place VARCHAR(100),
    description VARCHAR(200),
    document_image VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_document_type (document_type),
    INDEX idx_holder_name (holder_name),
    INDEX idx_document_number (document_number)
);

-- Table des annonces
CREATE TABLE IF NOT EXISTS announcements (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    document_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    loss_date DATE NOT NULL,
    loss_location VARCHAR(200) NOT NULL,
    loss_city VARCHAR(100),
    loss_postal_code VARCHAR(10),
    reward_amount DECIMAL(10,2),
    reward_description VARCHAR(200),
    status ENUM('ACTIVE', 'RESOLVED', 'EXPIRED', 'CANCELLED') DEFAULT 'ACTIVE',
    is_urgent BOOLEAN DEFAULT FALSE,
    contact_preference VARCHAR(20),
    expires_at TIMESTAMP,
    resolved_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_document_id (document_id),
    INDEX idx_status (status),
    INDEX idx_loss_city (loss_city),
    INDEX idx_loss_postal_code (loss_postal_code),
    INDEX idx_is_urgent (is_urgent),
    INDEX idx_expires_at (expires_at),
    INDEX idx_created_at (created_at)
);

-- Table des messages
CREATE TABLE IF NOT EXISTS messages (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    sender_id BIGINT NOT NULL,
    receiver_id BIGINT NOT NULL,
    announcement_id BIGINT NOT NULL,
    content TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    message_type VARCHAR(20) DEFAULT 'CONTACT',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (receiver_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (announcement_id) REFERENCES announcements(id) ON DELETE CASCADE,
    INDEX idx_sender_id (sender_id),
    INDEX idx_receiver_id (receiver_id),
    INDEX idx_announcement_id (announcement_id),
    INDEX idx_is_read (is_read),
    INDEX idx_created_at (created_at)
);

-- Insertion d'un utilisateur administrateur par défaut
INSERT INTO users (first_name, last_name, email, phone, password, is_active, is_verified) 
VALUES ('Admin', 'System', 'admin@lostdocuments.com', '0123456789', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE);

-- Attribution du rôle admin
INSERT INTO user_roles (user_id, roles) VALUES (1, 'ADMIN');

-- Insertion d'utilisateurs de test
INSERT INTO users (first_name, last_name, email, phone, password, is_active, is_verified) 
VALUES 
('Jean', 'Dupont', 'jean.dupont@email.com', '0123456780', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE),
('Marie', 'Martin', 'marie.martin@email.com', '0123456781', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE),
('Pierre', 'Durand', 'pierre.durand@email.com', '0123456782', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE);

-- Attribution des rôles utilisateur
INSERT INTO user_roles (user_id, roles) VALUES 
(2, 'USER'),
(3, 'USER'),
(4, 'USER');

-- Insertion de documents de test
INSERT INTO documents (document_type, document_number, holder_name, holder_first_name, birth_date, birth_place, description) 
VALUES 
('CARTE_IDENTITE', '123456789', 'Dupont', 'Jean', '1985-05-15', 'Paris', 'Carte nationale d\'identité française'),
('PASSEPORT', 'AB1234567', 'Martin', 'Marie', '1990-08-22', 'Lyon', 'Passeport français'),
('CARTE_GRISE', '1234567890123456', 'Durand', 'Pierre', '1988-12-10', 'Marseille', 'Carte grise véhicule');

-- Insertion d'annonces de test
INSERT INTO announcements (user_id, document_id, title, description, loss_date, loss_location, loss_city, loss_postal_code, is_urgent, expires_at) 
VALUES 
(2, 1, 'Carte d\'identité perdue', 'J\'ai perdu ma carte d\'identité dans le métro ligne 1', '2024-01-15', 'Métro Châtelet-Les Halles', 'Paris', '75001', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(3, 2, 'Passeport égaré', 'Mon passeport a été égaré lors d\'un voyage', '2024-01-20', 'Aéroport Charles de Gaulle', 'Roissy', '95700', TRUE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(4, 3, 'Carte grise volée', 'Ma carte grise a été volée avec mon portefeuille', '2024-01-25', 'Place Bellecour', 'Lyon', '69002', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY));

-- Insertion de messages de test
INSERT INTO messages (sender_id, receiver_id, announcement_id, content, message_type) 
VALUES 
(3, 2, 1, 'Bonjour, j\'ai trouvé une carte d\'identité qui pourrait être la vôtre. Pouvez-vous me contacter ?', 'CONTACT'),
(4, 3, 2, 'Salut Marie, j\'ai vu votre annonce. Je pense avoir trouvé votre passeport.', 'CONTACT');

-- Création d'un utilisateur modérateur
INSERT INTO users (first_name, last_name, email, phone, password, is_active, is_verified) 
VALUES ('Moderator', 'System', 'moderator@lostdocuments.com', '0123456783', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE);

INSERT INTO user_roles (user_id, roles) VALUES (5, 'MODERATOR');

-- Affichage des informations de connexion
SELECT 'Base de données créée avec succès!' as message;
SELECT 'Utilisateurs créés:' as info;
SELECT id, first_name, last_name, email, roles FROM users u 
JOIN user_roles ur ON u.id = ur.user_id 
ORDER BY u.id;

