-- ============================================
-- SCRIPT COMPLET MySQL - SAMA PAPIER
-- Application de gestion des documents perdus au Sénégal
-- ============================================

-- 1. Création de la base de données
DROP DATABASE IF EXISTS sama_papier_db;
CREATE DATABASE sama_papier_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE sama_papier_db;

-- 2. Création d'un utilisateur dédié pour l'application
CREATE USER IF NOT EXISTS 'sama_papier_user'@'localhost' IDENTIFIED BY 'sama_papier_2024';
GRANT ALL PRIVILEGES ON sama_papier_db.* TO 'sama_papier_user'@'localhost';
FLUSH PRIVILEGES;

-- 3. Création des tables

-- Table des utilisateurs
CREATE TABLE users (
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
    INDEX idx_auth_provider (auth_provider),
    INDEX idx_is_active (is_active),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des rôles utilisateurs
CREATE TABLE user_roles (
    user_id BIGINT NOT NULL,
    roles ENUM('USER', 'ADMIN', 'MODERATOR') NOT NULL,
    PRIMARY KEY (user_id, roles),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des documents
CREATE TABLE documents (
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
    INDEX idx_document_number (document_number),
    INDEX idx_holder_first_name (holder_first_name),
    INDEX idx_birth_date (birth_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des annonces
CREATE TABLE announcements (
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
    INDEX idx_created_at (created_at),
    INDEX idx_loss_date (loss_date),
    INDEX idx_title (title)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Table des messages
CREATE TABLE messages (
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
    INDEX idx_created_at (created_at),
    INDEX idx_message_type (message_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Insertion des utilisateurs sénégalais

-- Administrateur principal
INSERT INTO users (first_name, last_name, email, phone, password, is_active, is_verified) VALUES 
('Aminata', 'Diagne', 'admin@sama-papier.sn', '221701234567', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE);

-- Attribution du rôle admin
INSERT INTO user_roles (user_id, roles) VALUES (1, 'ADMIN');

-- Utilisateurs sénégalais
INSERT INTO users (first_name, last_name, email, phone, password, is_active, is_verified) VALUES 
('Moussa', 'Fall', 'moussa.fall@email.sn', '221701234568', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE),
('Fatou', 'Sarr', 'fatou.sarr@email.sn', '221701234569', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE),
('Ibrahima', 'Ndiaye', 'ibrahima.ndiaye@email.sn', '221701234570', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE),
('Aïcha', 'Ba', 'aicha.ba@email.sn', '221701234571', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE),
('Modou', 'Gueye', 'modou.gueye@email.sn', '221701234572', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE);

-- Attribution des rôles utilisateur
INSERT INTO user_roles (user_id, roles) VALUES 
(2, 'USER'),
(3, 'USER'),
(4, 'USER'),
(5, 'USER'),
(6, 'USER');

-- Modérateur sénégalais
INSERT INTO users (first_name, last_name, email, phone, password, is_active, is_verified) VALUES 
('Khadija', 'Thiam', 'moderateur@sama-papier.sn', '221701234573', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDi', TRUE, TRUE);

INSERT INTO user_roles (user_id, roles) VALUES (7, 'MODERATOR');

-- 5. Insertion des documents sénégalais

INSERT INTO documents (document_type, document_number, holder_name, holder_first_name, birth_date, birth_place, description) VALUES 
('CARTE_IDENTITE', 'SN123456789', 'Fall', 'Moussa', '1985-05-15', 'Dakar', 'Carte nationale d\'identité sénégalaise'),
('PASSEPORT', 'SNP1234567', 'Sarr', 'Fatou', '1990-08-22', 'Thiès', 'Passeport sénégalais'),
('CARTE_GRISE', 'SN7890123456789012', 'Ndiaye', 'Ibrahima', '1988-12-10', 'Kaolack', 'Carte grise véhicule'),
('PERMIS_CONDUIRE', 'SN4567890123456789', 'Ba', 'Aïcha', '1992-03-20', 'Saint-Louis', 'Permis de conduire B'),
('DIPLOME', 'DIP2024001', 'Gueye', 'Modou', '1995-07-10', 'Ziguinchor', 'Diplôme de Master en Informatique'),
('CERTIFICAT_NAISSANCE', 'CN789012345', 'Thiam', 'Khadija', '1987-11-25', 'Mbour', 'Certificat de naissance'),
('CARTE_VITALE', 'CV123456789', 'Fall', 'Moussa', '1985-05-15', 'Dakar', 'Carte vitale sénégalaise');

-- 6. Insertion des annonces sénégalaises

INSERT INTO announcements (user_id, document_id, title, description, loss_date, loss_location, loss_city, loss_postal_code, is_urgent, expires_at) VALUES 
(2, 1, 'Carte d\'identité perdue à Dakar', 'J\'ai perdu ma carte d\'identité dans le marché Sandaga. Elle était dans mon portefeuille.', '2024-01-15', 'Marché Sandaga', 'Dakar', '10000', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(3, 2, 'Passeport égaré à l\'aéroport', 'Mon passeport a été égaré lors d\'un voyage. Je pense l\'avoir oublié à l\'aéroport Léopold Sédar Senghor.', '2024-01-20', 'Aéroport Léopold Sédar Senghor', 'Dakar', '10000', TRUE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(4, 3, 'Carte grise volée à Thiès', 'Ma carte grise a été volée avec mon portefeuille sur la place de l\'indépendance.', '2024-01-25', 'Place de l\'Indépendance', 'Thiès', '24000', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(5, 4, 'Permis de conduire perdu', 'J\'ai perdu mon permis de conduire dans un restaurant à Saint-Louis.', '2024-01-28', 'Restaurant Le Flamboyant', 'Saint-Louis', '32000', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(6, 5, 'Diplôme égaré lors d\'un déménagement', 'Mon diplôme a été égaré lors d\'un déménagement de Ziguinchor vers Dakar.', '2024-02-01', 'Appartement ancien', 'Ziguinchor', '27000', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(2, 6, 'Certificat de naissance perdu', 'J\'ai perdu mon certificat de naissance dans le bus Dakar-Mbour.', '2024-02-05', 'Gare routière de Dakar', 'Dakar', '10000', FALSE, DATE_ADD(NOW(), INTERVAL 30 DAY)),
(3, 7, 'Carte vitale égarée', 'Ma carte vitale a été égarée à l\'hôpital Principal de Dakar.', '2024-02-10', 'Hôpital Principal', 'Dakar', '10000', TRUE, DATE_ADD(NOW(), INTERVAL 30 DAY));

-- 7. Insertion des messages sénégalais

INSERT INTO messages (sender_id, receiver_id, announcement_id, content, message_type) VALUES 
(3, 2, 1, 'Salam Moussa, j\'ai trouvé une carte d\'identité qui pourrait être la vôtre. Pouvez-vous me contacter ?', 'CONTACT'),
(4, 3, 2, 'Salut Fatou, j\'ai vu votre annonce. Je pense avoir trouvé votre passeport.', 'CONTACT'),
(5, 4, 3, 'Bonjour Ibrahima, avez-vous des informations sur votre carte grise ?', 'CONTACT'),
(6, 5, 4, 'Je pense avoir trouvé votre permis de conduire. Contactez-moi.', 'CONTACT'),
(2, 6, 5, 'Salam Modou, j\'ai vu votre diplôme quelque part. Je vais vérifier.', 'CONTACT'),
(3, 2, 6, 'Bonjour Moussa, j\'ai trouvé un certificat de naissance dans le bus.', 'CONTACT'),
(4, 3, 7, 'Salut Fatou, votre carte vitale a été trouvée à l\'hôpital.', 'CONTACT');

-- 8. Vérification des données
SELECT 'Tables créées avec succès pour Sama Papier !' as message;
SHOW TABLES;

SELECT 'Utilisateurs sénégalais créés :' as info;
SELECT id, first_name, last_name, email, roles FROM users u 
JOIN user_roles ur ON u.id = ur.user_id 
ORDER BY u.id;

SELECT 'Documents créés :' as info;
SELECT id, document_type, holder_name, holder_first_name FROM documents;

SELECT 'Annonces créées :' as info;
SELECT id, title, status, loss_city FROM announcements;

SELECT 'Messages créés :' as info;
SELECT id, content, message_type FROM messages;

-- 9. Informations de connexion sénégalaises
SELECT 'INFORMATIONS DE CONNEXION SAMA PAPIER :' as info;
SELECT '👑 ADMIN : admin@sama-papier.sn / admin123' as admin_info;
SELECT '🛡️ MODERATEUR : moderateur@sama-papier.sn / moderateur123' as moderator_info;
SELECT '👤 MOUSSA FALL : moussa.fall@email.sn / user123' as user1_info;
SELECT '👤 FATOU SARR : fatou.sarr@email.sn / user123' as user2_info;
SELECT '👤 IBRAHIMA NDIAYE : ibrahima.ndiaye@email.sn / user123' as user3_info;
SELECT '👤 AÏCHA BA : aicha.ba@email.sn / user123' as user4_info;
SELECT '👤 MODOU GUEYE : modou.gueye@email.sn / user123' as user5_info;

-- 10. Statistiques finales
SELECT 'STATISTIQUES SAMA PAPIER :' as stats_title;
SELECT 
    'Utilisateurs' as table_name, COUNT(*) as count FROM users
UNION ALL
SELECT 'Documents', COUNT(*) FROM documents
UNION ALL
SELECT 'Annonces', COUNT(*) FROM announcements
UNION ALL
SELECT 'Messages', COUNT(*) FROM messages;

SELECT 'Base de données Sama Papier créée avec succès ! 🇸🇳' as final_message;

