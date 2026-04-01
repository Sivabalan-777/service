<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class SupportTicketRepository
{
    public function all(): array
    {
        return MockStore::all('support_tickets');
    }

    public function find(string $id): ?array
    {
        foreach ($this->all() as $ticket) {
            if (($ticket['id'] ?? '') === $id) {
                return $ticket;
            }
        }

        return null;
    }

    public function create(array $payload): array
    {
        return MockStore::append('support_tickets', $payload);
    }
}
