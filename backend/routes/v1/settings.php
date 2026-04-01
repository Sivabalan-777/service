<?php
declare(strict_types=1);

use App\Controllers\V1\SettingsController;

$router->get('/api/v1/settings', [SettingsController::class, 'show']);
$router->post('/api/v1/settings/update', [SettingsController::class, 'update']);
