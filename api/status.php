<?php
// API Status Check

require_once 'db_config.php';

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');

// Check database connection
if ($conn) {
    // Get counts
    $adsCount = pg_fetch_result(pg_query($conn, "SELECT COUNT(*) FROM ads"), 0, 0);
    $categoriesCount = pg_fetch_result(pg_query($conn, "SELECT COUNT(*) FROM categories"), 0, 0);
    
    echo json_encode([
        'status' => 'online',
        'database' => 'connected',
        'timestamp' => date('Y-m-d H:i:s'),
        'stats' => [
            'ads' => intval($adsCount),
            'categories' => intval($categoriesCount)
        ],
        'endpoints' => [
            'GET /api/get_ads.php' => 'Get all ads',
            'GET /api/get_categories.php' => 'Get all categories',
            'GET /api/search_ads.php?q=keyword' => 'Search ads',
            'POST /api/post_ad.php' => 'Post new ad (JSON body)',
            'DELETE /api/delete_ad.php?id=X' => 'Delete ad',
            'GET /api/init_db.php' => 'Initialize database (run once)'
        ]
    ]);
    
    pg_close($conn);
} else {
    http_response_code(500);
    echo json_encode([
        'status' => 'error',
        'database' => 'disconnected',
        'message' => 'Cannot connect to PostgreSQL'
    ]);
}
?>
