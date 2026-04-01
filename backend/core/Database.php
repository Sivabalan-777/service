<?php
declare(strict_types=1);

namespace Core;

final class Database
{
    public static function connection(): array
    {
        return require dirname(__DIR__) . '/config/database.php';
    }
}
