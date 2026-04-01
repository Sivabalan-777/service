<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Repositories\TechnicianRepository;
use App\Services\AdminService;
use App\Services\BookingService;
use App\Services\SettingsService;
use App\Services\SupportService;
use Core\Request;
use Core\Response;

final class AdminController
{
    public function __construct(
        private readonly AdminService $admin = new AdminService(),
        private readonly BookingService $bookings = new BookingService(),
        private readonly SupportService $support = new SupportService(),
        private readonly SettingsService $settings = new SettingsService(),
        private readonly TechnicianRepository $technicians = new TechnicianRepository(),
    ) {
    }

    public function dashboard(Request $request): never
    {
        Response::success($this->admin->dashboard());
    }

    public function bookings(Request $request): never
    {
        Response::success($this->bookings->index());
    }

    public function bookingDetail(Request $request): never
    {
        $booking = $this->bookings->show((string) $request->query('id', ''));
        $booking ? Response::success($booking) : Response::error('Booking not found', 404);
    }

    public function supportDetail(Request $request): never
    {
        $ticket = $this->support->detail((string) $request->query('id', ''));
        $ticket ? Response::success($ticket) : Response::error('Support ticket not found', 404);
    }

    public function technicians(Request $request): never
    {
        Response::success($this->technicians->all());
    }

    public function technicianDetail(Request $request): never
    {
        $technician = $this->technicians->find((int) $request->query('id', 0));
        $technician ? Response::success($technician) : Response::error('Technician not found', 404);
    }

    public function customers(Request $request): never
    {
        Response::success($this->admin->customers());
    }

    public function customerDetail(Request $request): never
    {
        foreach ($this->admin->customers() as $customer) {
            if (($customer['id'] ?? 0) === (int) $request->query('id', 0)) {
                Response::success($customer);
            }
        }

        Response::error('Customer not found', 404);
    }

    public function analytics(Request $request): never
    {
        Response::success($this->admin->analytics());
    }

    public function alerts(Request $request): never
    {
        Response::success($this->admin->alerts());
    }

    public function settings(Request $request): never
    {
        Response::success($this->settings->show());
    }
}
