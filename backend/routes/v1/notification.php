<?php
declare(strict_types=1);

use App\Controllers\V1\NotificationController;

$router->get('/api/v1/notifications', [NotificationController::class, 'index']);
$router->post('/api/v1/notifications/read', [NotificationController::class, 'markRead']);
