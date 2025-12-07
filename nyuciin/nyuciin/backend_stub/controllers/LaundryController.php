<?php
// LaundryController.php
// CRUD controller for `laundries` table. Copy into your backend controllers folder
// and wire it from your router (see routes snippet).

header('Content-Type: application/json; charset=utf-8');

// Try to include your database bootstrap that creates a PDO instance in $pdo
if (!file_exists(__DIR__ . '/../config/database.php')) {
    if (file_exists(__DIR__ . '/../../config/database.php')) {
        require_once __DIR__ . '/../../config/database.php';
    }
} else {
    require_once __DIR__ . '/../config/database.php';
}

if (!isset($pdo) && isset($GLOBALS['pdo'])) $pdo = $GLOBALS['pdo'];
if (!isset($pdo) && isset($GLOBALS['db'])) $pdo = $GLOBALS['db'];

if (!isset($pdo) || !$pdo instanceof PDO) {
    http_response_code(500);
    echo json_encode(['status' => false, 'message' => 'Database connection not found. Edit LaundryController.php to point to your DB bootstrap.']);
    exit;
}

function jsonResp($status, $msg = '', $data = null) {
    echo json_encode(['status' => $status, 'message' => $msg, 'data' => $data]);
    exit;
}

$method = $_SERVER['REQUEST_METHOD'];
$id = isset($_GET['id']) ? intval($_GET['id']) : null;

// GET: list laundries, optionally with aggregated layanan
if ($method === 'GET') {
    $sql = "SELECT l.id, l.nama_laundry, l.alamat, COALESCE(l.no_hp, l.nomor_telp, '') AS no_hp, l.foto, l.created_at
            FROM laundries l
            ORDER BY l.id DESC";
    $stmt = $pdo->query($sql);
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    jsonResp(true, 'Daftar laundries', $rows);
}

$input = json_decode(file_get_contents('php://input'), true) ?? $_POST;

// POST: create laundry
if ($method === 'POST') {
    $nama = isset($input['nama']) ? trim($input['nama']) : (isset($input['nama_laundry']) ? trim($input['nama_laundry']) : '');
    $alamat = isset($input['alamat']) ? trim($input['alamat']) : null;
    $no_hp = isset($input['no_hp']) ? trim($input['no_hp']) : (isset($input['nomor_telp']) ? trim($input['nomor_telp']) : null);
    $foto = isset($input['foto']) ? trim($input['foto']) : null;

    if ($nama === '') { http_response_code(400); jsonResp(false, 'nama is required'); }

    $stmt = $pdo->prepare('INSERT INTO laundries (nama_laundry, alamat, no_hp, foto, created_at) VALUES (:nama, :alamat, :no_hp, :foto, NOW())');
    $ok = $stmt->execute(['nama' => $nama, 'alamat' => $alamat, 'no_hp' => $no_hp, 'foto' => $foto]);
    if ($ok) {
        $newId = (int)$pdo->lastInsertId();
        $stmt2 = $pdo->prepare('SELECT * FROM laundries WHERE id = :id');
        $stmt2->execute(['id' => $newId]);
        $row = $stmt2->fetch(PDO::FETCH_ASSOC);
        jsonResp(true, 'Laundry created', $row);
    }
    jsonResp(false, 'Failed to create laundry');
}

// PUT: update laundry
if ($method === 'PUT') {
    if (!$id) { http_response_code(400); jsonResp(false, 'ID is required for update'); }
    $nama = array_key_exists('nama', $input) ? trim($input['nama']) : (array_key_exists('nama_laundry', $input) ? trim($input['nama_laundry']) : null);
    $alamat = array_key_exists('alamat', $input) ? $input['alamat'] : null;
    $no_hp = array_key_exists('no_hp', $input) ? $input['no_hp'] : (array_key_exists('nomor_telp', $input) ? $input['nomor_telp'] : null);
    $foto = array_key_exists('foto', $input) ? $input['foto'] : null;

    $fields = [];
    $params = ['id' => $id];
    if ($nama !== null) { $fields[] = 'nama_laundry = :nama'; $params['nama'] = $nama; }
    if ($alamat !== null) { $fields[] = 'alamat = :alamat'; $params['alamat'] = $alamat; }
    if ($no_hp !== null) { $fields[] = 'no_hp = :no_hp'; $params['no_hp'] = $no_hp; }
    if ($foto !== null) { $fields[] = 'foto = :foto'; $params['foto'] = $foto; }
    if (empty($fields)) { jsonResp(false, 'No fields to update'); }

    $sql = 'UPDATE laundries SET ' . implode(', ', $fields) . ' WHERE id = :id';
    $stmt = $pdo->prepare($sql);
    $ok = $stmt->execute($params);
    if ($ok) {
        $stmt2 = $pdo->prepare('SELECT * FROM laundries WHERE id = :id');
        $stmt2->execute(['id' => $id]);
        $row = $stmt2->fetch(PDO::FETCH_ASSOC);
        jsonResp(true, 'Laundry updated', $row);
    }
    jsonResp(false, 'Failed to update laundry');
}

// DELETE: remove laundry
if ($method === 'DELETE') {
    if (!$id) { http_response_code(400); jsonResp(false, 'ID is required for delete'); }
    $stmt = $pdo->prepare('DELETE FROM laundries WHERE id = :id');
    $ok = $stmt->execute(['id' => $id]);
    if ($ok) jsonResp(true, 'Laundry deleted');
    jsonResp(false, 'Failed to delete laundry');
}

http_response_code(405);
jsonResp(false, 'Method not allowed');

?>
