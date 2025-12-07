# Backend Integration Guide: Laundry CRUD with JWT Authentication

This guide walks you through installing and wiring the `LaundryController` into your XAMPP backend so the Flutter app can create/update/delete laundries with database persistence.

## Files Provided

- `controllers/LaundryController.php` — Full CRUD controller with JWT validation
- `routes/laundry_route_snippet.txt` — Routing snippet to add to `routes/api.php`
- `sql/create_laundry_table.sql` — SQL to create the laundries table (if needed)

## Installation Steps

### Step 1: Copy the Controller

Copy `controllers/LaundryController.php` to your XAMPP backend controllers folder:

```
Source: c:\nyuciin\nyuciin\backend_stub\controllers\LaundryController.php
Dest:   C:\xampp\htdocs\backend\controllers\LaundryController.php
```

### Step 2: Update Database Bootstrap Path (if needed)

Edit `LaundryController.php` at the top:

```php
// Line ~9-11, adjust the path to match your DB bootstrap file:
if (!file_exists(__DIR__ . '/../config/database.php')) {
    if (file_exists(__DIR__ . '/../../config/database.php')) {
        require_once __DIR__ . '/../../config/database.php';
    }
} else {
    require_once __DIR__ . '/../config/database.php';
}
```

Ensure this file creates a PDO instance in a variable like `$pdo`, `$db`, or `$conn`.

### Step 3: Wire Router

Edit your router file (`C:\xampp\htdocs\backend\routes\api.php`) and add this routing snippet:

```php
// Add this somewhere in the route handling (near other controller routes):
if ($route === 'laundry') {
    require_once __DIR__ . '/../controllers/LaundryController.php';
    // LaundryController handles GET/POST/PUT/DELETE and exits with JSON
}
```

### Step 4: Create Table (if needed)

If the `laundries` table doesn't exist, run the SQL in `sql/create_laundry_table.sql`:

```sql
CREATE TABLE IF NOT EXISTS `laundries` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `nama_laundry` VARCHAR(255) NOT NULL,
  `alamat` TEXT NULL,
  `no_hp` VARCHAR(20) NULL,
  `foto` VARCHAR(255) NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

Run this in phpMyAdmin or MySQL CLI on the `db_laundry` database.

### Step 5: Restart Apache (if needed)

After copying files and editing the router, restart Apache via XAMPP Control Panel.

## API Endpoints

All endpoints require:
- `GET ?route=laundry` — List all laundries (no auth required)
- `POST ?route=laundry` — Create laundry (requires `Authorization: Bearer <JWT>` header)
- `PUT ?route=laundry&id=<id>` — Update laundry (requires auth)
- `DELETE ?route=laundry&id=<id>` — Delete laundry (requires auth)

### Example Requests (PowerShell)

**Create:**
```powershell
$headers = @{
    'Content-Type' = 'application/json'
    'Authorization' = 'Bearer YOUR_JWT_TOKEN_HERE'
}
$body = @{
    nama = 'Cabang Baru'
    alamat = 'Jalan Raya No 1'
    no_hp = '081234567890'
} | ConvertTo-Json

Invoke-RestMethod -Method Post -Uri "http://localhost/backend/public/index.php?route=laundry" `
    -Headers $headers -Body $body
```

**List:**
```powershell
Invoke-RestMethod -Method Get -Uri "http://localhost/backend/public/index.php?route=laundry"
```

**Update:**
```powershell
$headers = @{
    'Content-Type' = 'application/json'
    'Authorization' = 'Bearer YOUR_JWT_TOKEN_HERE'
}
$body = @{
    nama = 'Cabang Updated'
    alamat = 'Alamat Baru'
} | ConvertTo-Json

Invoke-RestMethod -Method Put -Uri "http://localhost/backend/public/index.php?route=laundry&id=3" `
    -Headers $headers -Body $body
```

**Delete:**
```powershell
$headers = @{
    'Authorization' = 'Bearer YOUR_JWT_TOKEN_HERE'
}

Invoke-RestMethod -Method Delete -Uri "http://localhost/backend/public/index.php?route=laundry&id=3" `
    -Headers $headers
```

## Flutter App Changes (Already Done)

- `AdminLaundryPage` now accepts a `token` parameter and passes it to `LaundryService` calls.
- `AdminDashboard` passes `token: widget.token` when navigating to `AdminLaundryPage`.
- `LaundryService` methods send `Authorization: Bearer $token` header on POST/PUT/DELETE.

## Verification

1. Log in as admin/superadmin in the Flutter app.
2. Navigate to "Kelola Cabang Laundry".
3. Click "Tambah Cabang" and fill in the form.
4. Press "Tambah" and observe:
   - Loading spinner appears.
   - On success, list reloads from the database.
   - Check phpMyAdmin → `laundries` table to confirm the new row exists.

## Troubleshooting

- **401 Unauthorized:** Controller received an invalid/missing JWT token. Ensure the Flutter app is logged in and the token is valid.
- **500 Internal Server Error:** Check Apache error log (`C:\xampp\apache\logs\error.log`) for details. Most common cause is incorrect DB bootstrap include path.
- **Data not persisting:** Verify the SQL executed successfully and the `laundries` table exists in phpMyAdmin.
- **GET returns empty list but rows exist:** Refresh the page or restart the Flutter app.

