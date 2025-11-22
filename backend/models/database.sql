-- ============================================
-- DATABASE SCHEMA FOR PORTFOLIO WEBSITE
-- ============================================

-- Create Database
CREATE DATABASE IF NOT EXISTS portfolio_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE portfolio_db;

-- ============================================
-- 1. USERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(50) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  full_name VARCHAR(100),
  bio TEXT,
  profile_image VARCHAR(500),
  phone VARCHAR(20),
  location VARCHAR(100),
  website VARCHAR(255),
  github_url VARCHAR(255),
  linkedin_url VARCHAR(255),
  twitter_url VARCHAR(255),
  role ENUM('admin', 'user') DEFAULT 'user',
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_username (username),
  INDEX idx_email (email),
  INDEX idx_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 2. PORTFOLIO ITEMS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS portfolio_items (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  type ENUM('project', 'photo', 'certificate') NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  image_url VARCHAR(500),
  thumbnail_url VARCHAR(500),
  date DATE,
  status ENUM('draft', 'published', 'archived') DEFAULT 'published',
  view_count INT DEFAULT 0,
  is_featured BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_user_id (user_id),
  INDEX idx_type (type),
  INDEX idx_status (status),
  INDEX idx_featured (is_featured),
  INDEX idx_date (date),
  FULLTEXT idx_search (title, description)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 3. PROJECTS TABLE (Detail untuk Project)
-- ============================================
CREATE TABLE IF NOT EXISTS projects (
  id INT PRIMARY KEY AUTO_INCREMENT,
  portfolio_item_id INT NOT NULL,
  project_url VARCHAR(500),
  github_url VARCHAR(500),
  demo_url VARCHAR(500),
  client_name VARCHAR(100),
  duration VARCHAR(50),
  team_size INT,
  project_type ENUM('personal', 'client', 'open-source', 'company') DEFAULT 'personal',
  start_date DATE,
  end_date DATE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (portfolio_item_id) REFERENCES portfolio_items(id) ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_portfolio_item (portfolio_item_id),
  INDEX idx_project_type (project_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 4. CERTIFICATES TABLE (Detail untuk Certificate)
-- ============================================
CREATE TABLE IF NOT EXISTS certificates (
  id INT PRIMARY KEY AUTO_INCREMENT,
  portfolio_item_id INT NOT NULL,
  issuer VARCHAR(100) NOT NULL,
  certificate_url VARCHAR(500),
  credential_id VARCHAR(100),
  issue_date DATE NOT NULL,
  expiry_date DATE,
  is_expired BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (portfolio_item_id) REFERENCES portfolio_items(id) ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_portfolio_item (portfolio_item_id),
  INDEX idx_issuer (issuer),
  INDEX idx_issue_date (issue_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 5. TECHNOLOGIES/SKILLS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS technologies (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(50) UNIQUE NOT NULL,
  category ENUM('frontend', 'backend', 'database', 'devops', 'design', 'other') NOT NULL,
  icon_url VARCHAR(500),
  proficiency_level ENUM('beginner', 'intermediate', 'advanced', 'expert') DEFAULT 'intermediate',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_category (category),
  INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 6. PROJECT_TECHNOLOGIES (Many-to-Many)
-- ============================================
CREATE TABLE IF NOT EXISTS project_technologies (
  id INT PRIMARY KEY AUTO_INCREMENT,
  project_id INT NOT NULL,
  technology_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (technology_id) REFERENCES technologies(id) ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY unique_project_tech (project_id, technology_id),
  INDEX idx_project (project_id),
  INDEX idx_technology (technology_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 7. CONTACT MESSAGES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS contact_messages (
  id INT PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) NOT NULL,
  subject VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  status ENUM('unread', 'read', 'replied', 'archived') DEFAULT 'unread',
  ip_address VARCHAR(45),
  user_agent VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_status (status),
  INDEX idx_email (email),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 8. GALLERY/PHOTOS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS gallery (
  id INT PRIMARY KEY AUTO_INCREMENT,
  portfolio_item_id INT NOT NULL,
  category VARCHAR(50),
  tags JSON,
  camera_info VARCHAR(100),
  location VARCHAR(100),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (portfolio_item_id) REFERENCES portfolio_items(id) ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_portfolio_item (portfolio_item_id),
  INDEX idx_category (category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 9. TESTIMONIALS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS testimonials (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  client_name VARCHAR(100) NOT NULL,
  client_position VARCHAR(100),
  client_company VARCHAR(100),
  client_image VARCHAR(500),
  testimonial TEXT NOT NULL,
  rating INT CHECK (rating >= 1 AND rating <= 5),
  project_id INT,
  is_featured BOOLEAN DEFAULT FALSE,
  status ENUM('pending', 'approved', 'rejected') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_user (user_id),
  INDEX idx_status (status),
  INDEX idx_featured (is_featured)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 10. BLOG POSTS TABLE (Optional)
-- ============================================
CREATE TABLE IF NOT EXISTS blog_posts (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  slug VARCHAR(255) UNIQUE NOT NULL,
  excerpt TEXT,
  content LONGTEXT NOT NULL,
  featured_image VARCHAR(500),
  category VARCHAR(50),
  tags JSON,
  status ENUM('draft', 'published', 'archived') DEFAULT 'draft',
  view_count INT DEFAULT 0,
  publish_date DATETIME,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  INDEX idx_user (user_id),
  INDEX idx_slug (slug),
  INDEX idx_status (status),
  INDEX idx_publish_date (publish_date),
  FULLTEXT idx_search (title, excerpt, content)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 11. SETTINGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS settings (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  setting_key VARCHAR(50) NOT NULL,
  setting_value TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
  UNIQUE KEY unique_user_setting (user_id, setting_key),
  INDEX idx_setting_key (setting_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- 12. ACTIVITY LOG TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS activity_logs (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT,
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(50),
  entity_id INT,
  ip_address VARCHAR(45),
  user_agent VARCHAR(255),
  details JSON,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX idx_user (user_id),
  INDEX idx_action (action),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================
-- INSERT DEFAULT DATA
-- ============================================

-- Insert default admin user
-- Password: admin123 (hashed with bcrypt)  
INSERT INTO users (username, password, email, full_name, role)
VALUES ('admin', '$2a$10$u7uT8qvGfGf2Zj0l7iJcEe3SOD6m5m6wZQ2qf4RDXKrC7Y6p6hCVa', 'admin@example.com', 'Admin User', 'admin');


-- Insert sample technologies
INSERT INTO technologies (name, category, proficiency_level) VALUES
('React', 'frontend', 'expert'),
('Next.js', 'frontend', 'expert'),
('Vue.js', 'frontend', 'advanced'),
('Tailwind CSS', 'frontend', 'expert'),
('JavaScript', 'frontend', 'expert'),
('TypeScript', 'frontend', 'advanced'),
('Node.js', 'backend', 'expert'),
('Express.js', 'backend', 'expert'),
('PHP', 'backend', 'advanced'),
('MySQL', 'database', 'expert'),
('MongoDB', 'database', 'advanced'),
('PostgreSQL', 'database', 'intermediate'),
('Git', 'devops', 'expert'),
('Docker', 'devops', 'intermediate'),
('AWS', 'devops', 'intermediate'),
('Figma', 'design', 'advanced'),
('Adobe XD', 'design', 'intermediate');

-- Insert sample portfolio items
INSERT INTO portfolio_items (user_id, type, title, description, date, is_featured) VALUES
(1, 'project', 'E-Commerce Platform', 'Full-stack e-commerce website with payment integration', '2024-01-15', TRUE),
(1, 'project', 'Task Management App', 'Real-time task management application with team collaboration', '2023-12-10', TRUE),
(1, 'certificate', 'AWS Certified Developer', 'Amazon Web Services Developer Associate Certification', '2023-11-20', FALSE),
(1, 'certificate', 'React Advanced Patterns', 'Advanced React.js course completion certificate', '2023-10-05', FALSE);

-- Insert sample project details
INSERT INTO projects (portfolio_item_id, project_url, github_url, project_type, start_date, end_date) VALUES
(1, 'https://example-ecommerce.com', 'https://github.com/user/ecommerce', 'client', '2023-10-01', '2024-01-15'),
(2, 'https://taskmanager.com', 'https://github.com/user/taskmanager', 'personal', '2023-11-01', '2023-12-10');

-- Insert sample certificates
INSERT INTO certificates (portfolio_item_id, issuer, issue_date) VALUES
(3, 'Amazon Web Services', '2023-11-20'),
(4, 'Udemy', '2023-10-05');

-- Insert sample project technologies
INSERT INTO project_technologies (project_id, technology_id) VALUES
(1, 1), (1, 2), (1, 4), (1, 7), (1, 10), -- E-commerce project technologies
(2, 1), (2, 7), (2, 11); -- Task management project technologies

-- ============================================
-- USEFUL VIEWS
-- ============================================

-- View: Portfolio Items with User Info
CREATE OR REPLACE VIEW vw_portfolio_items AS
SELECT 
  pi.*,
  u.username,
  u.full_name,
  u.email
FROM portfolio_items pi
JOIN users u ON pi.user_id = u.id;

-- View: Projects with Technologies
CREATE OR REPLACE VIEW vw_projects_with_tech AS
SELECT 
  p.*,
  pi.title,
  pi.description,
  pi.image_url,
  GROUP_CONCAT(t.name) AS technologies
FROM projects p
JOIN portfolio_items pi ON p.portfolio_item_id = pi.id
LEFT JOIN project_technologies pt ON p.id = pt.project_id
LEFT JOIN technologies t ON pt.technology_id = t.id
GROUP BY p.id;

-- View: User Statistics
CREATE OR REPLACE VIEW vw_user_statistics AS
SELECT 
  u.id,
  u.username,
  u.full_name,
  COUNT(DISTINCT CASE WHEN pi.type = 'project' THEN pi.id END) AS total_projects,
  COUNT(DISTINCT CASE WHEN pi.type = 'certificate' THEN pi.id END) AS total_certificates,
  COUNT(DISTINCT CASE WHEN pi.type = 'photo' THEN pi.id END) AS total_photos,
  SUM(pi.view_count) AS total_views,
  COUNT(DISTINCT t.id) AS total_testimonials
FROM users u
LEFT JOIN portfolio_items pi ON u.id = pi.user_id
LEFT JOIN testimonials t ON u.id = t.user_id
GROUP BY u.id;

-- ============================================
-- STORED PROCEDURES
-- ============================================

-- Procedure: Get Portfolio Stats
DELIMITER //
CREATE PROCEDURE GetPortfolioStats(IN p_user_id INT)
BEGIN
  SELECT 
    (SELECT COUNT(*) FROM portfolio_items WHERE user_id = p_user_id AND type = 'project') AS total_projects,
    (SELECT COUNT(*) FROM portfolio_items WHERE user_id = p_user_id AND type = 'certificate') AS total_certificates,
    (SELECT COUNT(*) FROM portfolio_items WHERE user_id = p_user_id AND type = 'photo') AS total_photos,
    (SELECT SUM(view_count) FROM portfolio_items WHERE user_id = p_user_id) AS total_views,
    (SELECT COUNT(*) FROM contact_messages WHERE status = 'unread') AS unread_messages;
END //
DELIMITER ;

-- Procedure: Increment View Count
DELIMITER //
CREATE PROCEDURE IncrementViewCount(IN p_item_id INT)
BEGIN
  UPDATE portfolio_items 
  SET view_count = view_count + 1 
  WHERE id = p_item_id;
END //
DELIMITER ;

-- ============================================
-- TRIGGERS
-- ============================================

-- Trigger: Log activity when portfolio item is created
DELIMITER //
CREATE TRIGGER trg_portfolio_item_created
AFTER INSERT ON portfolio_items
FOR EACH ROW
BEGIN
  INSERT INTO activity_logs (user_id, action, entity_type, entity_id, details)
  VALUES (NEW.user_id, 'CREATE', 'portfolio_item', NEW.id, JSON_OBJECT('type', NEW.type, 'title', NEW.title));
END //
DELIMITER ;

-- Trigger: Log activity when portfolio item is updated
DELIMITER //
CREATE TRIGGER trg_portfolio_item_updated
AFTER UPDATE ON portfolio_items
FOR EACH ROW
BEGIN
  INSERT INTO activity_logs (user_id, action, entity_type, entity_id, details)
  VALUES (NEW.user_id, 'UPDATE', 'portfolio_item', NEW.id, JSON_OBJECT('type', NEW.type, 'title', NEW.title));
END //
DELIMITER ;

-- Trigger: Check certificate expiry
DELIMITER //
CREATE TRIGGER trg_check_certificate_expiry
BEFORE UPDATE ON certificates
FOR EACH ROW
BEGIN
  IF NEW.expiry_date IS NOT NULL AND NEW.expiry_date < CURDATE() THEN
    SET NEW.is_expired = TRUE;
  ELSE
    SET NEW.is_expired = FALSE;
  END IF;
END //
DELIMITER ;

-- ============================================
-- INDEXES FOR OPTIMIZATION
-- ============================================

-- Additional composite indexes for common queries
CREATE INDEX idx_portfolio_user_type ON portfolio_items(user_id, type);
CREATE INDEX idx_portfolio_user_status ON portfolio_items(user_id, status);
CREATE INDEX idx_portfolio_featured ON portfolio_items(is_featured, status);

-- ============================================
-- SAMPLE QUERIES
-- ============================================

/*
-- Get all projects with technologies for a user
SELECT 
  pi.id,
  pi.title,
  pi.description,
  pi.image_url,
  pi.date,
  GROUP_CONCAT(t.name) AS technologies
FROM portfolio_items pi
JOIN projects p ON pi.id = p.portfolio_item_id
LEFT JOIN project_technologies pt ON p.id = pt.project_id
LEFT JOIN technologies t ON pt.technology_id = t.id
WHERE pi.user_id = 1 AND pi.type = 'project'
GROUP BY pi.id
ORDER BY pi.date DESC;

-- Get portfolio statistics
CALL GetPortfolioStats(1);

-- Search portfolio items
SELECT * FROM portfolio_items
WHERE MATCH(title, description) AGAINST('web development' IN NATURAL LANGUAGE MODE);

-- Get featured items
SELECT * FROM portfolio_items
WHERE is_featured = TRUE AND status = 'published'
ORDER BY created_at DESC;
*/

-- ============================================
-- END OF SCHEMA
-- ============================================