<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class NotificationRepository
{
    public function all(): array
    {
        return MockStore::all('notifications');
    }

    public function append(array $payload): array
    {
        return MockStore::append('notifications', $payload);
    }

    public function markAllRead(): array
    {
        $items = array_map(
            static fn (array $item): array => [...$item, 'read' => true],
            $this->all(),
        );

        MockStore::set('notifications', $items);
        return $items;
    }
}
