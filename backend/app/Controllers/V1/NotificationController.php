<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\NotificationService;
use Core\Request;
use Core\Response;

final class NotificationController
{
    public function __construct(private readonly NotificationService $notifications = new NotificationService())
    {
    }

    public function index(Request $request): never
    {
        Response::success($this->notifications->all());
    }

    public function markRead(Request $request): never
    {
        Response::success($this->notifications->markRead(), 'Notifications marked as read');
    }
}
