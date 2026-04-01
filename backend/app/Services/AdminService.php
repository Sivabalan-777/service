<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\BookingRepository;
use App\Repositories\SupportTicketRepository;
use App\Repositories\TechnicianRepository;
use App\Repositories\UserRepository;

final class AdminService
{
    public function __construct(
        private readonly BookingRepository $bookings = new BookingRepository(),
        private readonly SupportTicketRepository $tickets = new SupportTicketRepository(),
        private readonly TechnicianRepository $technicians = new TechnicianRepository(),
        private readonly UserRepository $users = new UserRepository(),
    ) {
    }

    public function dashboard(): array
    {
        return [
            'bookings' => count($this->bookings->all()),
            'tickets' => count($this->tickets->all()),
            'technicians' => count($this->technicians->all()),
            'customers' => count(array_filter($this->users->all(), static fn (array $user): bool => ($user['role'] ?? '') === 'user')),
        ];
    }

    public function analytics(): array
    {
        return [
            'revenue' => 'Rs 7372k',
            'active_jobs' => 1,
            'support_threads' => 1,
        ];
    }

    public function alerts(): array
    {
        return [
            ['type' => 'estimate', 'message' => 'One order is waiting for customer estimate approval.'],
            ['type' => 'repair', 'message' => 'One repair is currently in progress.'],
        ];
    }

    public function customers(): array
    {
        return array_values(array_filter($this->users->all(), static fn (array $user): bool => ($user['role'] ?? '') === 'user'));
    }
}
