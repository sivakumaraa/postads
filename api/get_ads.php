<?php
// Get all ads from database

require_once 'db_config.php';

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');

// Query to get all ads with category info
$sql = "SELECT 
    a.*,
    c.color as category_color
FROM ads a
LEFT JOIN categories c ON a.category = c.name
WHERE a.is_deleted = FALSE
ORDER BY a.created_at DESC";

$result = pg_query($conn, $sql);

if (!$result) {
    http_response_code(500);
    echo json_encode(['error' => 'Query failed: ' . pg_last_error($conn)]);
    pg_close($conn);
    exit;
}

$ads = [];
while ($row = pg_fetch_assoc($result)) {
    $ads[] = [
        'id' => $row['id'],
        'title' => $row['title'],
        'description' => $row['description'],
        'price' => $row['price'] ? floatval($row['price']) : null,
        'category' => $row['category'],
        'location' => $row['location'],
        'image_url' => $row['image_url'] ?: 'https://via.placeholder.com/300x200?text=No+Image',
        'view_count' => intval($row['view_count']),
        'created_at' => $row['created_at'],
        'source' => $row['source'],
        'source_reference' => $row['source_reference'],
        'source_date' => $row['source_date'],
        'contact_name' => $row['contact_name'],
        'contact_phone' => $row['contact_phone'],
        'contact_email' => $row['contact_email'],
        'is_synced' => $row['is_synced'] === 't',
        'is_offline' => $row['is_offline'] === 't'
    ];
}

echo json_encode(['success' => true, 'ads' => $ads, 'count' => count($ads)]);

pg_free_result($result);
pg_close($conn);
?>
