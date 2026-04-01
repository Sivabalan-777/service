<?php
declare(strict_types=1);

namespace App\Repositories;

final class ServiceRepository
{
    public function all(): array
    {
        return [
            ['id' => 1, 'name' => 'Screen Repair'],
            ['id' => 2, 'name' => 'Battery Replacement'],
            ['id' => 3, 'name' => 'Pickup & Delivery'],
        ];
    }
}
