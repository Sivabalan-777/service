<?php
declare(strict_types=1);

use App\Controllers\V1\AdminController;

$router->get('/api/v1/admin/dashboard', [AdminController::class, 'dashboard']);
$router->get('/api/v1/admin/bookings', [AdminController::class, 'bookings']);
$router->get('/api/v1/admin/bookings/show', [AdminController::class, 'bookingDetail']);
$router->get('/api/v1/admin/support/show', [AdminController::class, 'supportDetail']);
$router->get('/api/v1/admin/technicians', [AdminController::class, 'technicians']);
$router->get('/api/v1/admin/technicians/show', [AdminController::class, 'technicianDetail']);
$router->get('/api/v1/admin/customers', [AdminController::class, 'customers']);
$router->get('/api/v1/admin/customers/show', [AdminController::class, 'customerDetail']);
$router->get('/api/v1/admin/analytics', [AdminController::class, 'analytics']);
$router->get('/api/v1/admin/alerts', [AdminController::class, 'alerts']);
$router->get('/api/v1/admin/settings', [AdminController::class, 'settings']);
