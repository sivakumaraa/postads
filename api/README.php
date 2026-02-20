<?php
// PostgreSQL Backend API for PostAds Flutter App
// Deploy these files to your Namecheap hosting

/*
SETUP INSTRUCTIONS:
===================

1. Update Database Credentials:
   Edit db_config.php and replace placeholders with your Namecheap PostgreSQL info:
   
   $DB_HOST = 'localhost';
   $DB_NAME = 'your_database_name';
   $DB_USER = 'your_username';
   $DB_PASS = 'your_password';

2. Find your PostgreSQL credentials in Namecheap:
   - Login to cPanel
   - Go to "PostgreSQL Databases"
   - Note: Database name, username, password
   - Host is usually 'localhost' for shared hosting

3. Upload API files:
   - Create /api/ folder in your public_html/PostAds/
   - Upload all .php files to /api/

4. Initialize Database:
   Visit: https://www.perspectivetechnology.in/PostAds/api/init_db.php
   This creates all required tables

5. Test API:
   Visit: https://www.perspectivetechnology.in/PostAds/api/status.php
   Should show: {"status":"online","database":"connected"}

API ENDPOINTS:
==============

GET  /api/status.php         - Check API status
GET  /api/init_db.php        - Initialize database (run once)
GET  /api/get_ads.php        - Get all ads
GET  /api/get_categories.php - Get all categories
GET  /api/search_ads.php?q=iphone&category=Electronics - Search ads
POST /api/post_ad.php        - Post new ad
DELETE /api/delete_ad.php?id=123 - Delete ad

POST Example (JSON body):
{
    "title": "iPhone 13",
    "description": "Great condition",
    "price": 50000,
    "category": "Electronics",
    "location": "Chennai",
    "contact_phone": "+91 98765 43210"
}

FLUTTER INTEGRATION:
====================

Update API_BASE_URL in lib/services/api_service.dart:

const String API_BASE_URL = 'https://www.perspectivetechnology.in/PostAds/api';

SECURITY NOTES:
===============

1. This is a basic API for demonstration
2. Add authentication for production use
3. Consider adding rate limiting
4. Sanitize all inputs (already done via parameterized queries)
5. Use HTTPS only in production

TROUBLESHOOTING:
================

- "Database connection failed": Check credentials in db_config.php
- "Query failed": Check PostgreSQL is running
- "CORS error": Headers are already set in each file
- "500 error": Check Namecheap PHP error logs
*/
?>
