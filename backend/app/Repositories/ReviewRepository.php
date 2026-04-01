<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class ReviewRepository
{
    public function all(): array
    {
        return MockStore::all('reviews');
    }

    public function create(array $payload): array
    {
        return MockStore::append('reviews', $payload);
    }
}
