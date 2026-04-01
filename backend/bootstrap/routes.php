<?php
declare(strict_types=1);

$router = require __DIR__ . '/app.php';

require dirname(__DIR__) . '/routes/v1/auth.php';
require dirname(__DIR__) . '/routes/v1/user.php';
require dirname(__DIR__) . '/routes/v1/booking.php';
require dirname(__DIR__) . '/routes/v1/tracking.php';
require dirname(__DIR__) . '/routes/v1/payment.php';
require dirname(__DIR__) . '/routes/v1/support.php';
require dirname(__DIR__) . '/routes/v1/review.php';
require dirname(__DIR__) . '/routes/v1/notification.php';
require dirname(__DIR__) . '/routes/v1/profile.php';
require dirname(__DIR__) . '/routes/v1/settings.php';
require dirname(__DIR__) . '/routes/v1/admin.php';

return $router;
