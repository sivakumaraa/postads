<?php
// Post a new ad

require_once 'db_config.php';

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

// Get POST data
$data = json_decode(file_get_contents('php://input'), true);

if (!$data) {
    http_response_code(400);
    echo json_encode(['error' => 'Invalid JSON data']);
    pg_close($conn);
    exit;
}

// Validate required fields
if (empty($data['title']) || empty($data['description']) || empty($data['category']) || empty($data['location'])) {
    http_response_code(400);
    echo json_encode(['error' => 'Missing required fields: title, description, category, location']);
    pg_close($conn);
    exit;
}

// Prepare insert query
$sql = "INSERT INTO ads (
    title, description, price, category, location, 
    image_url, source, source_reference, source_date,
    contact_name, contact_phone, contact_email, user_id
) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13) 
RETURNING id";

// Prepare parameters
$params = [
    $data['title'],
    $data['description'],
    $data['price'] ?? null,
    $data['category'],
    $data['location'],
    $data['image_url'] ?? 'https://via.placeholder.com/300x200?text=No+Image',
    $data['source'] ?? 'user',
    $data['source_reference'] ?? null,
    $data['source_date'] ?? null,
    $data['contact_name'] ?? null,
    $data['contact_phone'] ?? null,
    $data['contact_email'] ?? null,
    $data['user_id'] ?? 'guest'
];

// Execute query
$result = pg_query_params($conn, $sql, $params);

if ($result) {
    $row = pg_fetch_assoc($result);
    $adId = $row['id'];
    
    // Update category ad count
    pg_query_params($conn, 
        "UPDATE categories SET ad_count = ad_count + 1 WHERE name = $1",
        [$data['category']]
    );
    
    echo json_encode([
        'success' => true,
        'message' => 'Ad posted successfully',
        'ad_id' => $adId
    ]);
    
    pg_free_result($result);
} else {
    http_response_code(500);
    echo json_encode(['error' => 'Failed to insert ad: ' . pg_last_error($conn)]);
}

pg_close($conn);
?>
