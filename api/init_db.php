<?php
// Initialize Database Tables
// Run this once to create all required tables

require_once 'db_config.php';

// Set header to JSON
header('Content-Type: application/json');

// SQL to create tables
$sql = "
-- Categories table
CREATE TABLE IF NOT EXISTS categories (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    icon VARCHAR(50) DEFAULT 'category',
    color VARCHAR(20) DEFAULT 'blue',
    ad_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Ads table
CREATE TABLE IF NOT EXISTS ads (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    price DECIMAL(12,2),
    category VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL,
    image_url TEXT,
    view_count INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    user_id VARCHAR(100),
    source VARCHAR(20) DEFAULT 'user',
    source_reference VARCHAR(255),
    source_date DATE,
    contact_name VARCHAR(100),
    contact_phone VARCHAR(20),
    contact_email VARCHAR(100),
    is_synced BOOLEAN DEFAULT TRUE,
    is_offline BOOLEAN DEFAULT FALSE,
    is_deleted BOOLEAN DEFAULT FALSE,
    deleted_at TIMESTAMP
);

-- User search preferences table
CREATE TABLE IF NOT EXISTS user_search_preferences (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(100) NOT NULL,
    keyword VARCHAR(100) NOT NULL,
    category VARCHAR(100),
    min_price DECIMAL(12,2),
    max_price DECIMAL(12,2),
    location VARCHAR(100),
    notify_on_new_match BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(100) NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    ad_id INTEGER,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Insert default categories
INSERT INTO categories (name, icon, color) VALUES
    ('Electronics', 'devices', 'blue'),
    ('Vehicles', 'car', 'green'),
    ('Home & Garden', 'home', 'orange'),
    ('Jobs', 'work', 'purple'),
    ('Services', 'build', 'teal'),
    ('Real Estate', 'apartment', 'red'),
    ('Fashion', 'shopping', 'pink'),
    ('Books', 'book', 'brown')
ON CONFLICT (name) DO NOTHING;
";

// Execute SQL
$result = pg_query($conn, $sql);

if ($result) {
    echo json_encode([
        'success' => true,
        'message' => 'Database initialized successfully',
        'tables_created' => ['categories', 'ads', 'user_search_preferences', 'notifications']
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Failed to initialize database: ' . pg_last_error($conn)
    ]);
}

pg_close($conn);
?>
