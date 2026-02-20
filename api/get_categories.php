<?php
// Get all categories

require_once 'db_config.php';

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');

// Query to get all categories
$result = pg_query($conn, "SELECT * FROM categories ORDER BY name");

if (!$result) {
    http_response_code(500);
    echo json_encode(['error' => 'Query failed: ' . pg_last_error($conn)]);
    pg_close($conn);
    exit;
}

$categories = [];
while ($row = pg_fetch_assoc($result)) {
    $categories[] = [
        'id' => $row['id'],
        'name' => $row['name'],
        'icon' => $row['icon'],
        'color' => $row['color'],
        'ad_count' => intval($row['ad_count'])
    ];
}

echo json_encode(['success' => true, 'categories' => $categories, 'count' => count($categories)]);

pg_free_result($result);
pg_close($conn);
?>
