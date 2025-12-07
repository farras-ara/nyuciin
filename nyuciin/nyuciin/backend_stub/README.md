# Backend: Layanan (service) scaffold

This folder contains a ready-to-use PHP controller, routing snippet, and SQL to add a simple `layanan` CRUD API to your backend.

Files added:
- `controllers/LayananController.php` : controller that handles GET/POST/PUT/DELETE for `layanan` using PDO.
- `routes/layanan_route_snippet.txt` : paste this into your router (`routes/api.php`) to forward `?route=layanan` requests to the controller.
- `sql/create_layanan_table.sql` : SQL to create the `layanan` table.

Installation steps
1. Copy `controllers/LayananController.php` into your backend controllers folder (e.g. `C:\xampp\htdocs\backend\controllers\`).
2. Ensure your DB bootstrap file (that creates a PDO instance) is included by the controller. The controller tries to `require_once __DIR__ . '/../config/database.php'`; edit that path if your DB file lives elsewhere. The bootstrap should expose a PDO instance in `$pdo` (or `$db` / `$conn`).
3. Add the snippet from `routes/layanan_route_snippet.txt` into your router file (e.g. `routes/api.php`) so requests for `?route=layanan` include the controller.
4. Create the table by executing `sql/create_layanan_table.sql` on your `db_laundry` database.
5. Restart Apache/XAMPP if needed.

Usage (HTTP examples)

Create (POST):
curl -X POST "http://localhost/backend/public/index.php?route=layanan" \
  -H "Content-Type: application/json" \
  -d '{"laundry_id":1,"nama_layanan":"Cuci Kiloan","harga":15000,"deskripsi":"Cuci biasa"}'

Update (PUT):
curl -X PUT "http://localhost/backend/public/index.php?route=layanan&id=5" \
  -H "Content-Type: application/json" \
  -d '{"nama_layanan":"Cuci Ekspres","harga":20000}'

List for a laundry (GET):
curl "http://localhost/backend/public/index.php?route=layanan&laundry_id=1"

Delete (DELETE):
curl -X DELETE "http://localhost/backend/public/index.php?route=layanan&id=5"

Notes
- The controller uses basic JSON responses: `{"status":true|false, "message":"...", "data":...}`.
- Adjust access control / authentication as needed (add JWT token check before creating/updating/deleting).
- If your DB bootstrap uses a variable other than `$pdo` the controller tries common alternatives, but you should adapt the include to match your project.
