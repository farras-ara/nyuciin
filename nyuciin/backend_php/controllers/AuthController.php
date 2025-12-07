<?php
class AuthController {
    private $conn;

    public function __construct($db) {
        $this->conn = $db;
    }

    public function login() {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            sendResponse(false, 'Method not allowed');
        }

        $input = json_decode(file_get_contents('php://input'), true);
        $email = isset($input['email']) ? trim($input['email']) : '';
        $password = isset($input['password']) ? trim($input['password']) : '';

        if (empty($email) || empty($password)) {
            sendResponse(false, 'Email dan password harus diisi');
        }

        // Query user from database
        $query = "SELECT id, email, password, name, role FROM users WHERE email = ? LIMIT 1";
        $stmt = $this->conn->prepare($query);
        
        if (!$stmt) {
            logError('Prepare failed: ' . $this->conn->error);
            sendResponse(false, 'Database error');
        }

        $stmt->bind_param('s', $email);
        $stmt->execute();
        $result = $stmt->get_result();

        if ($result->num_rows === 0) {
            sendResponse(false, 'Email atau password salah');
        }

        $user = $result->fetch_assoc();
        $stmt->close();

        // Verify password (using password_verify for hashed passwords)
        // If password is stored as plain text, just compare directly
        if (!password_verify($password, $user['password']) && $user['password'] !== $password) {
            sendResponse(false, 'Email atau password salah');
        }

        // Generate a simple token (in production, use JWT)
        $token = bin2hex(random_bytes(16));

        // Return success response
        sendResponse(true, 'Login berhasil', [
            'user' => [
                'id' => (int)$user['id'],
                'email' => $user['email'],
                'name' => $user['name'],
                'role' => $user['role']
            ],
            'token' => $token
        ]);
    }
}
?>
