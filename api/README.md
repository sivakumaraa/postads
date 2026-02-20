// PostAds PHP Backend API - README
// =================================

SETUP INSTRUCTIONS:
===================

1. Update Database Credentials:
   Edit db_config.php and replace with your Namecheap PostgreSQL info:
   
   $DB_HOST = 'localhost';
   $DB_NAME = 'your_database_name';
   $DB_USER = 'your_username';
   $DB_PASS = 'your_password';

2. Find PostgreSQL credentials in Namecheap cPanel:
   - Login to cPanel
   - Go to "PostgreSQL Databases"
   - Note: Database name, username, password
   - Host is usually 'localhost'

3. Upload API files:
   - Create /api/ folder in public_html/PostAds/
   - Upload all .php files to /api/

4. Initialize Database:
   Visit: https://www.perspectivetechnology.in/PostAds/api/init_db.php
   This creates all required tables

5. Test API:
   Visit: https://www.perspectivetechnology.in/PostAds/api/status.php
   Should show: {"status":"online","database":"connected"}

API ENDPOINTS:
==============

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | /api/status.php | Check API status |
| GET | /api/init_db.php | Initialize database |
| GET | /api/get_ads.php | Get all ads |
| GET | /api/get_categories.php | Get all categories |
| GET | /api/search_ads.php?q=keyword | Search ads |
| POST | /api/post_ad.php | Post new ad |
| DELETE | /api/delete_ad.php?id=X | Delete ad |

POST Example (JSON):
{
    "title": "iPhone 13",
    "description": "Great condition",
    "price": 50000,
    "category": "Electronics",
    "location": "Chennai",
    "contact_phone": "+91 98765 43210"
}

FLUTTER API SERVICE:
====================

See: lib/services/api_service.dart

Update API_BASE_URL:
const String API_BASE_URL = 'https://www.perspectivetechnology.in/PostAds/api';

SECURITY NOTES:
===============
- Basic API for demonstration
- Add authentication for production
- Use HTTPS only
- Inputs sanitized via parameterized queries

TROUBLESHOOTING:
================
- "Database connection failed": Check db_config.php credentials
- "500 error": Check Namecheap PHP error logs
- "CORS error": Headers already set in files
