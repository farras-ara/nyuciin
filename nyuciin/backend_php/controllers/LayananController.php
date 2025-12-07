<?php
class LayananController {
    private $conn;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function getLayananByLaundry() {
        if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
            sendResponse(false, 'Method not allowed');
        }

        // Get laundry_id from query parameter
        $laundry_id = isset($_GET['laundry_id']) ? (int)$_GET['laundry_id'] : 0;

        if ($laundry_id <= 0) {
            sendResponse(false, 'Laundry ID tidak valid');
        }

        // Query layanan for specific laundry
        $query = "
            SELECT 
                id,
                laundry_id,
                nama_layanan,
                harga,
                deskripsi
            FROM layanan 
            WHERE laundry_id = ?
            ORDER BY nama_layanan ASC
        ";

        $stmt = $this->conn->prepare($query);
        
        if (!$stmt) {
            logError('Prepare failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $stmt->bind_param('i', $laundry_id);
        $stmt->execute();
        $result = $stmt->get_result();

        $layanan = [];
        while ($row = $result->fetch_assoc()) {
            $row['id'] = (int)$row['id'];
            $row['laundry_id'] = (int)$row['laundry_id'];
            $row['harga'] = (int)$row['harga'];
            $layanan[] = $row;
        }

        $stmt->close();

        sendResponse(true, 'Data layanan berhasil diambil', $layanan);
    }
}
?>
