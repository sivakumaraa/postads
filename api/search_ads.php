<?php
// Search ads by keyword

require_once 'db_config.php';

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');

// Get search parameters
$keyword = $_GET['q'] ?? '';
$category = $_GET['category'] ?? '';
$location = $_GET['location'] ?? '';
$min_price = $_GET['min_price'] ?? '';
$max_price = $_GET['max_price'] ?? '';

// Build query
$params = [];
$conditions = [];

if ($keyword) {
    $conditions[] = "(title ILIKE $" . (count($params) + 1) . " OR description ILIKE $" . (count($params) + 1) . ")";
    $params[] = "%$keyword%";
}

if ($category) {
    $conditions[] = "category = $" . (count($params) + 1);
    $params[] = $category;
}

if ($location) {
    $conditions[] = "location ILIKE $" . (count($params) + 1);
    $params[] = "%$location%";
}

if ($min_price !== '') {
    $conditions[] = "price >= $" . (count($params) + 1);
    $params[] = floatval($min_price);
}

if ($max_price !== '') {
    $conditions[] = "price <= $" . (count($params) + 1);
    $params[] = floatval($max_price);
}

// Add soft delete filter
$conditions[] = "is_deleted = FALSE";

$sql = "SELECT * FROM ads";
if (!empty($conditions)) {
    $sql .= " WHERE " . implode(" AND ", $conditions);
}
$sql .= " ORDER BY created_at DESC";

// Execute query
if (!empty($params)) {
    $result = pg_query_params($conn, $sql, $params);
} else {
    $result = pg_query($conn, $sql);
}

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
        'contact_phone' => $row['contact_phone']
    ];
}

echo json_encode([
    'success' => true, 
    'ads' => $ads, 
    'count' => count($ads),
    'search_params' => [
        'keyword' => $keyword,
        'category' => $category,
        'location' => $location
    ]
]);

pg_free_result($result);
pg_close($conn);
?>
