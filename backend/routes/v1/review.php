<?php
declare(strict_types=1);

use App\Controllers\V1\ReviewController;

$router->get('/api/v1/reviews', [ReviewController::class, 'index']);
$router->post('/api/v1/reviews/create', [ReviewController::class, 'create']);
