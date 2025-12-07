<?php
require_once 'config.php';

// Get the route from query parameter
$route = isset($_GET['route']) ? $_GET['route'] : '';

// Route handler
switch ($route) {
    case 'login':
        require 'controllers/AuthController.php';
        $auth = new AuthController($conn);
        $auth->login();
        break;

    case 'laundry':
        require 'controllers/LaundryController.php';
        $laundry = new LaundryController($conn);
        $laundry->getLaundryList();
        break;

    case 'layanan':
        require 'controllers/LayananController.php';
        $layanan = new LayananController($conn);
        $layanan->getLayananByLaundry();
        break;

    case 'pesanan':
        require 'controllers/PesananController.php';
        $pesanan = new PesananController($conn);
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $pesanan->createOrder();
        } else {
            sendResponse(false, 'Method not allowed');
        }
        break;

    case 'status':
        require 'controllers/PesananController.php';
        $pesanan = new PesananController($conn);
        if ($_SERVER['REQUEST_METHOD'] === 'GET') {
            $pesanan->getOrderStatus();
        } else {
            sendResponse(false, 'Method not allowed');
        }
        break;

    case 'bayar':
        require 'controllers/PesananController.php';
        $pesanan = new PesananController($conn);
        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
            $pesanan->payOrder();
        } else {
            sendResponse(false, 'Method not allowed');
        }
        break;

    default:
        sendResponse(false, 'Route not found');
}
?>
