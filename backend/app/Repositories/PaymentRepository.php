<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class PaymentRepository
{
    public function all(): array
    {
        return MockStore::all('payments');
    }

    public function create(array $payload): array
    {
        return MockStore::append('payments', $payload);
    }
}
