<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class SupportMessageRepository
{
    public function all(): array
    {
        return MockStore::all('support_messages');
    }

    public function byTicket(string $ticketId): array
    {
        return array_values(
            array_filter(
                $this->all(),
                static fn (array $message): bool => ($message['ticket_id'] ?? '') === $ticketId,
            ),
        );
    }

    public function create(array $payload): array
    {
        return MockStore::append('support_messages', $payload);
    }
}
