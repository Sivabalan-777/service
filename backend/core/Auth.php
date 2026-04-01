<?php
declare(strict_types=1);

namespace Core;

final class Auth
{
    public static function userFromToken(?string $token): ?array
    {
        $config = require dirname(__DIR__) . '/config/auth.php';

        return match ($token) {
            $config['user_token'] => ['id' => 1, 'role' => 'user', 'email' => 'user@gmail.com', 'name' => 'Alex Johnson'],
            $config['admin_token'] => ['id' => 900, 'role' => 'admin', 'email' => 'admin@gmail.com', 'name' => 'Service Admin'],
            default => null,
        };
    }
}
