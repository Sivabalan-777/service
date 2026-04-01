<?php
declare(strict_types=1);

use App\Controllers\V1\PaymentController;

$router->get('/api/v1/payments/history', [PaymentController::class, 'history']);
$router->post('/api/v1/payments/create', [PaymentController::class, 'create']);
$router->post('/api/v1/payments/verify', [PaymentController::class, 'verify']);
$router->get('/api/v1/payments/invoice', [PaymentController::class, 'invoice']);
$router->post('/api/v1/payments/refund', [PaymentController::class, 'refund']);
