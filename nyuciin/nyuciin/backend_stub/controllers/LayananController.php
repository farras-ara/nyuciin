<?php
// LayananController.php
// Simple controller for CRUD operations on `layanan` table.
// Drop into your backend `controllers/` folder and adjust the DB include path.

header('Content-Type: application/json; charset=utf-8');

// Adjust this path to your project's DB bootstrap that returns a PDO instance
// Example: require_once __DIR__ . '/../config/database.php'; // sets $pdo
if (!file_exists(__DIR__ . '/../config/database.php')) {
    // Try one level up (in case your structure differs)
    if (file_exists(__DIR__ . '/../../config/database.php')) {
        require_once __DIR__ . '/../../config/database.php';
    }
} else {
    require_once __DIR__ . '/../config/database.php';
}

if (!isset($pdo) && !isset($db) && !isset($conn)) {
    // Try common variable names
    if (isset($GLOBALS['pdo'])) $pdo = $GLOBALS['pdo'];
    if (isset($GLOBALS['db'])) $pdo = $GLOBALS['db'];
    if (isset($GLOBALS['conn'])) $pdo = $GLOBALS['conn'];
}

if (!isset($pdo) || !$pdo instanceof PDO) {
    http_response_code(500);
    echo json_encode(['status' => false, 'message' => 'Database connection not found. Edit LayananController.php to point to your DB bootstrap.']);
    exit;
}

function jsonResponse($status, $message = '', $data = null) {
    echo json_encode(['status' => $status, 'message' => $message, 'data' => $data]);
    exit;
}

$method = $_SERVER['REQUEST_METHOD'];
$id = isset($_GET['id']) ? intval($_GET['id']) : null;

// GET: list layanan (optionally filter by laundry_id)
if ($method === 'GET') {
    $laundryId = isset($_GET['laundry_id']) ? intval($_GET['laundry_id']) : null;
    if ($laundryId) {
        $stmt = $pdo->prepare('SELECT * FROM layanan WHERE laundry_id = :laundry_id ORDER BY id DESC');
        $stmt->execute(['laundry_id' => $laundryId]);
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        jsonResponse(true, 'Daftar layanan', $rows);
    } else {
        // return all layanan (caution on large datasets)
        $stmt = $pdo->query('SELECT * FROM layanan ORDER BY id DESC');
        $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
        jsonResponse(true, 'Semua layanan', $rows);
    }
}

$input = json_decode(file_get_contents('php://input'), true) ?? $_POST;

// POST: create layanan
if ($method === 'POST') {
    $laundry_id = isset($input['laundry_id']) ? intval($input['laundry_id']) : null;
    $nama = isset($input['nama_layanan']) ? trim($input['nama_layanan']) : (isset($input['name']) ? trim($input['name']) : '');
    $harga = isset($input['harga']) ? intval($input['harga']) : 0;
    $deskripsi = isset($input['deskripsi']) ? trim($input['deskripsi']) : null;

    if (!$laundry_id || $nama === '') {
        http_response_code(400);
        jsonResponse(false, 'Parameter tidak lengkap: laundry_id dan nama_layanan diperlukan');
    }

    $stmt = $pdo->prepare('INSERT INTO layanan (laundry_id, nama_layanan, harga, deskripsi, created_at) VALUES (:laundry_id, :nama, :harga, :deskripsi, NOW())');
    $ok = $stmt->execute(['laundry_id' => $laundry_id, 'nama' => $nama, 'harga' => $harga, 'deskripsi' => $deskripsi]);
    if ($ok) {
        $newId = (int)$pdo->lastInsertId();
        $stmt2 = $pdo->prepare('SELECT * FROM layanan WHERE id = :id');
        $stmt2->execute(['id' => $newId]);
        $row = $stmt2->fetch(PDO::FETCH_ASSOC);
        jsonResponse(true, 'Layanan dibuat', $row);
    }

    jsonResponse(false, 'Gagal membuat layanan');
}

// PUT: update layanan
if ($method === 'PUT') {
    if (!$id) { http_response_code(400); jsonResponse(false, 'ID layanan diperlukan untuk update'); }
    $nama = isset($input['nama_layanan']) ? trim($input['nama_layanan']) : null;
    $harga = isset($input['harga']) ? intval($input['harga']) : null;
    $deskripsi = array_key_exists('deskripsi', $input) ? $input['deskripsi'] : null;

    // Build dynamic query
    $fields = [];
    $params = ['id' => $id];
    if ($nama !== null) { $fields[] = 'nama_layanan = :nama'; $params['nama'] = $nama; }
    if ($harga !== null) { $fields[] = 'harga = :harga'; $params['harga'] = $harga; }
    if ($deskripsi !== null) { $fields[] = 'deskripsi = :deskripsi'; $params['deskripsi'] = $deskripsi; }
    if (empty($fields)) { jsonResponse(false, 'Tidak ada field untuk diupdate'); }

    $sql = 'UPDATE layanan SET ' . implode(', ', $fields) . ' WHERE id = :id';
    $stmt = $pdo->prepare($sql);
    $ok = $stmt->execute($params);
    if ($ok) {
        $stmt2 = $pdo->prepare('SELECT * FROM layanan WHERE id = :id');
        $stmt2->execute(['id' => $id]);
        $row = $stmt2->fetch(PDO::FETCH_ASSOC);
        jsonResponse(true, 'Layanan diperbarui', $row);
    }
    jsonResponse(false, 'Gagal memperbarui layanan');
}

// DELETE: remove layanan
if ($method === 'DELETE') {
    if (!$id) { http_response_code(400); jsonResponse(false, 'ID layanan diperlukan untuk delete'); }
    $stmt = $pdo->prepare('DELETE FROM layanan WHERE id = :id');
    $ok = $stmt->execute(['id' => $id]);
    if ($ok) jsonResponse(true, 'Layanan dihapus');
    jsonResponse(false, 'Gagal menghapus layanan');
}

// Fallback
http_response_code(405);
jsonResponse(false, 'Method not allowed');

?>