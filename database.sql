-- ============================================================
-- Remote System Monitoring & Incident Management Tool
-- Database Schema (MySQL)
-- ============================================================

CREATE DATABASE IF NOT EXISTS remote_monitor_db;
USE remote_monitor_db;

-- ----------------------------
-- Table: departments
-- ----------------------------
CREATE TABLE IF NOT EXISTS departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- ----------------------------
-- Table: categories
-- ----------------------------
CREATE TABLE IF NOT EXISTS categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- ----------------------------
-- Table: users
-- ----------------------------
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    username VARCHAR(80) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('Admin', 'Support Engineer') NOT NULL DEFAULT 'Support Engineer',
    department_id INT,
    is_active TINYINT(1) DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL
);

-- ----------------------------
-- Table: systems (monitored servers/services)
-- ----------------------------
CREATE TABLE IF NOT EXISTS systems (
    system_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    type VARCHAR(80) NOT NULL,        -- Server, Database, Application, etc.
    ip_address VARCHAR(50),
    cpu_usage FLOAT DEFAULT 0,
    ram_usage FLOAT DEFAULT 0,
    disk_usage FLOAT DEFAULT 0,
    ping_ms INT DEFAULT 0,
    uptime_percent FLOAT DEFAULT 99.9,
    status ENUM('Healthy', 'Warning', 'Down') DEFAULT 'Healthy',
    last_checked DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ----------------------------
-- Table: incidents
-- ----------------------------
CREATE TABLE IF NOT EXISTS incidents (
    incident_id VARCHAR(20) PRIMARY KEY,   -- e.g. INC-00001
    title VARCHAR(200) NOT NULL,
    description TEXT,
    category_id INT,
    priority ENUM('Low', 'Medium', 'High', 'Critical') DEFAULT 'Medium',
    department_id INT,
    assigned_to INT,                       -- user_id of engineer
    created_by INT,                        -- user_id of creator
    status ENUM('Open', 'In Progress', 'On Hold', 'Resolved', 'Closed') DEFAULT 'Open',
    screenshot_path VARCHAR(255),
    notes TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE SET NULL,
    FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    FOREIGN KEY (assigned_to) REFERENCES users(user_id) ON DELETE SET NULL,
    FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ----------------------------
-- Table: incident_logs (timeline/history)
-- ----------------------------
CREATE TABLE IF NOT EXISTS incident_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    incident_id VARCHAR(20) NOT NULL,
    action VARCHAR(100) NOT NULL,    -- Created, Assigned, Status Changed, Note Added, Resolved, Closed
    description TEXT,
    performed_by INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (incident_id) REFERENCES incidents(incident_id) ON DELETE CASCADE,
    FOREIGN KEY (performed_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ----------------------------
-- Table: assignments (history of who was assigned)
-- ----------------------------
CREATE TABLE IF NOT EXISTS assignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    incident_id VARCHAR(20) NOT NULL,
    engineer_id INT NOT NULL,
    assigned_by INT,
    assigned_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (incident_id) REFERENCES incidents(incident_id) ON DELETE CASCADE,
    FOREIGN KEY (engineer_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ----------------------------
-- Table: alerts
-- ----------------------------
CREATE TABLE IF NOT EXISTS alerts (
    alert_id INT AUTO_INCREMENT PRIMARY KEY,
    system_id INT,
    alert_type VARCHAR(100) NOT NULL,   -- High CPU, High RAM, Disk Full, Server Offline, etc.
    message VARCHAR(255),
    severity ENUM('Low', 'Medium', 'High', 'Critical') DEFAULT 'Medium',
    is_resolved TINYINT(1) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (system_id) REFERENCES systems(system_id) ON DELETE CASCADE
);

-- ----------------------------
-- Table: activity_logs (system-wide audit log)
-- ----------------------------
CREATE TABLE IF NOT EXISTS activity_logs (
    activity_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(150) NOT NULL,   -- Login, Logout, Incident Created, etc.
    details TEXT,
    ip_address VARCHAR(50),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO departments (name) VALUES
('IT Operations'), ('Network Engineering'), ('Database Administration'),
('Application Support'), ('Security'), ('Helpdesk');

INSERT INTO categories (name) VALUES
('Network'), ('Hardware'), ('Software'), ('Database'),
('Application'), ('Security'), ('Email'), ('Server'), ('Printer'), ('VPN'), ('Other');

-- Default users
-- Password for both = "password123" (hashed with werkzeug generate_password_hash)
-- Hash below generated using pbkdf2:sha256
INSERT INTO users (full_name, email, username, password_hash, role, department_id) VALUES
('System Admin', 'admin@company.com', 'admin',
 'pbkdf2:sha256:600000$8sUeQqVQ0nE3mY1z$5e6c2b4d6f6b7a2f8b9c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a',
 'Admin', 1),
('John Carter', 'john.carter@company.com', 'jcarter',
 'pbkdf2:sha256:600000$8sUeQqVQ0nE3mY1z$5e6c2b4d6f6b7a2f8b9c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a',
 'Support Engineer', 4),
('Priya Sharma', 'priya.sharma@company.com', 'psharma',
 'pbkdf2:sha256:600000$8sUeQqVQ0nE3mY1z$5e6c2b4d6f6b7a2f8b9c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a',
 'Support Engineer', 2);

-- NOTE: The password hashes above are placeholders for SQL reference only.
-- The application creates correct hashes automatically via utils/seed.py (recommended),
-- or you can reset passwords using the "Forgot/Reset" flow described in README.

INSERT INTO systems (name, type, ip_address, cpu_usage, ram_usage, disk_usage, ping_ms, uptime_percent, status) VALUES
('Application Server', 'Application', '10.0.0.10', 42, 60, 55, 20, 99.95, 'Healthy'),
('Database Server', 'Database', '10.0.0.11', 35, 70, 65, 15, 99.99, 'Healthy'),
('Email Server', 'Email', '10.0.0.12', 50, 55, 40, 25, 99.8, 'Healthy'),
('Authentication Server', 'Security', '10.0.0.13', 30, 45, 35, 18, 99.97, 'Healthy'),
('Backup Server', 'Server', '10.0.0.14', 20, 40, 80, 30, 99.5, 'Warning'),
('API Gateway', 'Application', '10.0.0.15', 60, 65, 50, 22, 99.9, 'Healthy');

INSERT INTO incidents (incident_id, title, description, category_id, priority, department_id, assigned_to, created_by, status, notes) VALUES
('INC-00001', 'Email server not sending outbound mail', 'Users report outgoing mail stuck in queue since 9 AM.', 7, 'High', 6, 2, 1, 'In Progress', 'Checked SMTP relay, investigating queue backlog.'),
('INC-00002', 'VPN connection drops intermittently', 'Remote employees losing VPN connection every 15-20 mins.', 10, 'Medium', 2, 3, 1, 'Open', NULL),
('INC-00003', 'Database server high CPU usage', 'DB server CPU spiking to 95% during peak hours.', 4, 'Critical', 3, 3, 1, 'Resolved', 'Identified runaway query, added index, resolved.');

INSERT INTO incident_logs (incident_id, action, description, performed_by) VALUES
('INC-00001', 'Created', 'Incident created and logged.', 1),
('INC-00001', 'Assigned', 'Assigned to John Carter.', 1),
('INC-00002', 'Created', 'Incident created and logged.', 1),
('INC-00003', 'Created', 'Incident created and logged.', 1),
('INC-00003', 'Resolved', 'Root cause identified and fixed.', 3);

INSERT INTO alerts (system_id, alert_type, message, severity, is_resolved) VALUES
(5, 'High Disk Usage', 'Backup Server disk usage at 80%, approaching threshold.', 'Medium', 0);
