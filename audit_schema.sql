--CREATE DATABASE audit_tool;
-- 创建数据库（如果需要）
-- CREATE DATABASE IF NOT EXISTS audit_tool;
USE audit_tool;

-- 项目表
CREATE TABLE projects (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    unit VARCHAR(255),
    start_date DATE,
    status ENUM('未开始', '进行中', '完成') DEFAULT '未开始',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 步骤表（关联项目，基于流程图阶段）
CREATE TABLE steps (
    id INT AUTO_INCREMENT PRIMARY KEY,
    project_id INT NOT NULL,
    stage VARCHAR(100),  -- e.g., '审计准备段'
    step_name VARCHAR(255),  -- e.g., '确定审计范围和类型'
    description TEXT,
    required_info TEXT,  -- JSON字符串存储填报要求
    status ENUM('未开始', '进行中', '完成', '待审批') DEFAULT '未开始',
    due_date DATE,
    completed_at TIMESTAMP,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE
);

-- 用户表
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('管理员', '审计员', '审核员') NOT NULL,
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 项目成员表（多对多关系）
CREATE TABLE project_members (
    id INT AUTO_INCREMENT PRIMARY KEY,
    project_id INT NOT NULL,
    user_id INT NOT NULL,
    FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_project_user (project_id, user_id)
);

-- 填报信息表
CREATE TABLE submissions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    step_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT,
    files JSON,
    status ENUM('待审核', '已批准', '已驳回') DEFAULT '待审核',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    reviewed_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    review_comment TEXT,
    FOREIGN KEY (step_id) REFERENCES steps(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 通知表
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    type VARCHAR(50),
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 示例数据插入
INSERT INTO projects (name, unit, start_date) VALUES ('示例审计项目', '公司A', '2025-07-28');
INSERT INTO users (username, password, role, email) VALUES ('admin', 'admin123', '管理员', 'admin@example.com');
INSERT INTO project_members (project_id, user_id) VALUES (1, 1);