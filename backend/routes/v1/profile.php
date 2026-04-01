<?php
declare(strict_types=1);

use App\Controllers\V1\ProfileController;

$router->get('/api/v1/profile', [ProfileController::class, 'show']);
$router->post('/api/v1/profile/update', [ProfileController::class, 'update']);
$router->get('/api/v1/profile/saved-devices', [ProfileController::class, 'savedDevices']);
$router->get('/api/v1/profile/service-history', [ProfileController::class, 'serviceHistory']);
$router->post('/api/v1/profile/change-password', [ProfileController::class, 'changePassword']);
