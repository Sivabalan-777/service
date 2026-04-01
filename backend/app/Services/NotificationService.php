<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\NotificationRepository;

final class NotificationService
{
    public function __construct(private readonly NotificationRepository $notifications = new NotificationRepository())
    {
    }

    public function all(): array
    {
        return $this->notifications->all();
    }

    public function markRead(): array
    {
        return $this->notifications->markAllRead();
    }
}
