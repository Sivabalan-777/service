<?php
declare(strict_types=1);

use App\Controllers\V1\SupportController;

$router->get('/api/v1/support/tickets', [SupportController::class, 'index']);
$router->get('/api/v1/support/tickets/show', [SupportController::class, 'show']);
$router->post('/api/v1/support/tickets/create', [SupportController::class, 'create']);
$router->post('/api/v1/support/messages/send', [SupportController::class, 'sendMessage']);
