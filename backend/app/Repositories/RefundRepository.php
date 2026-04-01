<?php
declare(strict_types=1);

namespace App\Repositories;

final class RefundRepository
{
    public function create(array $payload): array
    {
        return [...$payload, 'status' => 'Requested'];
    }
}
