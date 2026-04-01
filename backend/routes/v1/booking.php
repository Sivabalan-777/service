<?php
declare(strict_types=1);

use App\Controllers\V1\BookingController;

$router->get('/api/v1/bookings', [BookingController::class, 'index']);
$router->get('/api/v1/bookings/show', [BookingController::class, 'show']);
$router->post('/api/v1/bookings/create', [BookingController::class, 'create']);
$router->post('/api/v1/bookings/update-status', [BookingController::class, 'updateStatus']);
$router->post('/api/v1/bookings/accept-order', [BookingController::class, 'acceptOrder']);
$router->post('/api/v1/bookings/reject-order', [BookingController::class, 'rejectOrder']);
$router->post('/api/v1/bookings/send-estimate', [BookingController::class, 'sendEstimate']);
$router->post('/api/v1/bookings/approve-estimate', [BookingController::class, 'approveEstimate']);
$router->post('/api/v1/bookings/reject-estimate', [BookingController::class, 'rejectEstimate']);
$router->post('/api/v1/bookings/assign-technician', [BookingController::class, 'assignTechnician']);
$router->post('/api/v1/bookings/cancel', [BookingController::class, 'cancel']);
