<?php
declare(strict_types=1);

use App\Controllers\V1\TrackingController;

$router->get('/api/v1/tracking', [TrackingController::class, 'show']);
$router->get('/api/v1/tracking/technician-contact', [TrackingController::class, 'technicianContact']);
