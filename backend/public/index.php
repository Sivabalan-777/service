<?php
declare(strict_types=1);

use Core\Request;

$router = require dirname(__DIR__) . '/bootstrap/routes.php';
$request = Request::capture();
$router->dispatch($request);
