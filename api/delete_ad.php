<?php
// Soft delete an ad (marks as deleted but keeps in database)

require_once 'db_config.php';

// Set headers
header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: DELETE, POST');

// Get ad ID
$adId = $_GET['id'] ?? null;

if (!$adId) {
    http_response_code(400);
    echo json_encode(['error' => 'Missing ad ID']);
    pg_close($conn);
    exit;
}

// Soft delete - just mark as deleted instead of removing
$result = pg_query_params(
    $conn, 
    "UPDATE ads SET is_deleted = TRUE, deleted_at = CURRENT_TIMESTAMP WHERE id = $1 AND is_deleted = FALSE",
    [$adId]
);

if ($result) {
    $affected = pg_affected_rows($result);
    pg_free_result($result);
    
    if ($affected > 0) {
        echo json_encode([
            'success' => true, 
            'message' => 'Ad soft deleted successfully',
            'ad_id' => $adId
        ]);
    } else {
        http_response_code(404);
        echo json_encode(['error' => 'Ad not found or already deleted']);
    }
} else {
    http_response_code(500);
    echo json_encode(['error' => 'Failed to delete ad: ' . pg_last_error($conn)]);
}

pg_close($conn);
?>
