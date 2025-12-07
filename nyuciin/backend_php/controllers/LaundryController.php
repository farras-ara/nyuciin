<?php
class LaundryController {
    private $conn;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function getLaundryList() {
        if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
            sendResponse(false, 'Method not allowed');
        }

        // Query all laundries with their layanan
        $query = "
            SELECT 
                l.id, 
                l.nama_laundry as name,
                l.nama_laundry,
                l.alamat,
                l.nomor_telp,
                l.jam_buka,
                l.jam_tutup,
                JSON_ARRAYAGG(
                    JSON_OBJECT(
                        'id', ly.id,
                        'nama_layanan', ly.nama_layanan,
                        'harga', ly.harga
                    )
                ) as layanan
            FROM laundries l
            LEFT JOIN layanan ly ON l.id = ly.laundry_id
            GROUP BY l.id
            ORDER BY l.nama_laundry ASC
        ";

        $result = $this->conn->query($query);

        if (!$result) {
            logError('Query failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $laundries = [];
        while ($row = $result->fetch_assoc()) {
            // Parse JSON array properly
            $row['layanan'] = json_decode($row['layanan'], true);
            // Filter out null layanan
            $row['layanan'] = array_filter($row['layanan'], function($item) {
                return $item !== null;
            });
            $row['id'] = (int)$row['id'];
            $laundries[] = $row;
        }

        sendResponse(true, 'Data laundry berhasil diambil', $laundries);
    }
}
?>
