<?php
class PesananController {
    private $conn;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function createOrder() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }

        $input = json_decode(file_get_contents('php://input'), true);

        $user_id = isset($input['user_id']) ? (int)$input['user_id'] : 0;
        $laundry_id = isset($input['laundry_id']) ? (int)$input['laundry_id'] : 0;
        $layanan_id = isset($input['layanan_id']) ? (int)$input['layanan_id'] : 0;
        $jumlah = isset($input['jumlah']) ? (int)$input['jumlah'] : 0;
        $payment_method = isset($input['payment_method']) ? trim($input['payment_method']) : 'offline';

        // Validation
        if ($user_id <= 0 || $laundry_id <= 0 || $layanan_id <= 0 || $jumlah <= 0) {
            sendResponse(false, 'Data tidak lengkap atau tidak valid');
        }

        // Get layanan price
        $query = "SELECT harga FROM layanan WHERE id = ? AND laundry_id = ? LIMIT 1";
        $stmt = $this->conn->prepare($query);
        
        if (!$stmt) {
            logError('Prepare failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $stmt->bind_param('ii', $layanan_id, $laundry_id);
        $stmt->execute();
        $result = $stmt->get_result();

        if ($result->num_rows === 0) {
            $stmt->close();
            sendResponse(false, 'Layanan tidak ditemukan');
        }

        $layanan = $result->fetch_assoc();
        $total_harga = $layanan['harga'] * $jumlah;
        $stmt->close();

        // Insert order
        $status = 'pending';
        $is_paid = 0;
        $tanggal_pesan = date('Y-m-d H:i:s');

        $insertQuery = "
            INSERT INTO pesanan 
            (user_id, laundry_id, layanan_id, jumlah, total_harga, status, is_paid, payment_method, tanggal_pesan)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        ";

        $insertStmt = $this->conn->prepare($insertQuery);

        if (!$insertStmt) {
            logError('Prepare failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $insertStmt->bind_param(
            'iiiiisiss',
            $user_id,
            $laundry_id,
            $layanan_id,
            $jumlah,
            $total_harga,
            $status,
            $is_paid,
            $payment_method,
            $tanggal_pesan
        );

        if (!$insertStmt->execute()) {
            logError('Insert failed: ' . $insertStmt->error);
            $insertStmt->close();
            sendResponse(false, 'Gagal membuat pesanan: ' . $insertStmt->error);
        }

        $order_id = $insertStmt->insert_id;
        $insertStmt->close();

        sendResponse(true, 'Pesanan berhasil dibuat', [
            'id' => $order_id,
            'user_id' => $user_id,
            'laundry_id' => $laundry_id,
            'layanan_id' => $layanan_id,
            'jumlah' => $jumlah,
            'total_harga' => $total_harga,
            'status' => $status,
            'is_paid' => $is_paid,
            'payment_method' => $payment_method,
            'tanggal_pesan' => $tanggal_pesan
        ]);
    }

    public function getOrderStatus() {
        if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
            sendResponse(false, 'Method not allowed');
        }

        $user_id = isset($_GET['user_id']) ? (int)$_GET['user_id'] : 0;

        if ($user_id <= 0) {
            sendResponse(false, 'User ID tidak valid');
        }

        $query = "
            SELECT 
                p.id,
                p.user_id,
                p.laundry_id,
                p.layanan_id,
                p.jumlah,
                p.total_harga,
                p.status,
                p.is_paid,
                p.payment_method,
                p.tanggal_pesan,
                l.nama_laundry,
                ly.nama_layanan
            FROM pesanan p
            LEFT JOIN laundries l ON p.laundry_id = l.id
            LEFT JOIN layanan ly ON p.layanan_id = ly.id
            WHERE p.user_id = ?
            ORDER BY p.tanggal_pesan DESC
        ";

        $stmt = $this->conn->prepare($query);

        if (!$stmt) {
            logError('Prepare failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $stmt->bind_param('i', $user_id);
        $stmt->execute();
        $result = $stmt->get_result();

        $orders = [];
        while ($row = $result->fetch_assoc()) {
            $row['id'] = (int)$row['id'];
            $row['user_id'] = (int)$row['user_id'];
            $row['laundry_id'] = (int)$row['laundry_id'];
            $row['layanan_id'] = (int)$row['layanan_id'];
            $row['jumlah'] = (int)$row['jumlah'];
            $row['total_harga'] = (int)$row['total_harga'];
            $row['is_paid'] = (int)$row['is_paid'];
            $orders[] = $row;
        }

        $stmt->close();

        sendResponse(true, 'Data pesanan berhasil diambil', $orders);
    }

    public function payOrder() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }

        $input = json_decode(file_get_contents('php://input'), true);
        $order_id = isset($input['order_id']) ? (int)$input['order_id'] : 0;
        $method = isset($input['method']) ? trim($input['method']) : '';

        if ($order_id <= 0) {
            sendResponse(false, 'Order ID tidak valid');
        }

        // Update order status to paid
        $query = "UPDATE pesanan SET is_paid = 1, status = 'completed' WHERE id = ?";
        $stmt = $this->conn->prepare($query);

        if (!$stmt) {
            logError('Prepare failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $stmt->bind_param('i', $order_id);

        if (!$stmt->execute()) {
            logError('Update failed: ' . $stmt->error);
            $stmt->close();
            sendResponse(false, 'Gagal memproses pembayaran');
        }

        $stmt->close();

        sendResponse(true, 'Pembayaran berhasil diproses', [
            'order_id' => $order_id,
            'status' => 'completed',
            'is_paid' => 1
        ]);
    }
}
?>
