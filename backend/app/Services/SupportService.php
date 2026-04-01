<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\SupportMessageRepository;
use App\Repositories\SupportTicketRepository;

final class SupportService
{
    public function __construct(
        private readonly SupportTicketRepository $tickets = new SupportTicketRepository(),
        private readonly SupportMessageRepository $messages = new SupportMessageRepository(),
    ) {
    }

    public function tickets(): array
    {
        return $this->tickets->all();
    }

    public function detail(string $id): ?array
    {
        $ticket = $this->tickets->find($id);
        if ($ticket === null) {
            return null;
        }

        return [
            'ticket' => $ticket,
            'messages' => $this->messages->byTicket($id),
        ];
    }

    public function create(array $payload): array
    {
        return $this->tickets->create([
            'id' => 'TKT-' . (3000 + count($this->tickets->all()) + 1),
            'user_id' => 1,
            'category' => $payload['category'] ?? 'General',
            'status' => 'Open',
            'priority' => $payload['priority'] ?? 'Medium',
            'message' => $payload['message'] ?? '',
        ]);
    }

    public function sendMessage(array $payload): array
    {
        return $this->messages->create([
            'ticket_id' => $payload['ticket_id'] ?? '',
            'sender' => $payload['sender'] ?? 'user',
            'message' => $payload['message'] ?? '',
        ]);
    }
}
