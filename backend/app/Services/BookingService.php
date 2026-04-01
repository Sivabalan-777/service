<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\BookingRepository;

final class BookingService
{
    private $bookings;

    public function __construct()
    {
        $this->bookings = new BookingRepository();
    }

    public function index(): array
    {
        return $this->bookings->all();
    }

    public function show(string $id): ?array
    {
        return $this->bookings->find($id);
    }

    public function create(array $payload): array
    {
        $serviceMode = isset($payload['service_mode']) ? (string) $payload['service_mode'] : 'Pickup';
        if ($serviceMode === 'Delivery Return') {
            $serviceMode = 'Doorstep';
        }

        return $this->bookings->create([
            'id' => '#MS-' . (2050 + count($this->bookings->all())),
            'user_id' => isset($payload['user_id']) ? (int) $payload['user_id'] : 8,
            'device' => $payload['device'] ?? 'Unknown Device',
            'mobile_model' => $payload['mobile_model'] ?? '',
            'issue' => $payload['issue'] ?? 'General Issue',
            'service_mode' => $serviceMode,
            'slot' => $payload['slot'] ?? 'Tomorrow, 10 AM',
            'description' => $payload['description'] ?? '',
            'amount' => 'Pending admin estimate',
            'status' => 'Booked',
            'address' => $payload['address'] ?? 'Address pending',
            'technician' => 'Awaiting assignment',
            'latest_update' => 'Booking created successfully.',
            'is_paid' => false,
            'is_order_accepted_by_admin' => false,
            'is_estimate_approved_by_user' => false,
        ]);
    }

    public function updateStatus(string $id, string $status, ?string $latestUpdate = null): ?array
    {
        if ($id === '' || $status === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'status' => $status,
                'latest_update' => $latestUpdate ?? "Booking status updated to {$status}.",
            ],
        );
    }

    public function acceptOrder(string $id, ?string $latestUpdate = null): ?array
    {
        if ($id === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'status' => 'Accepted',
                'is_order_accepted_by_admin' => true,
                'latest_update' => $latestUpdate ?? 'Admin accepted the booking and started estimate review.',
            ],
        );
    }

    public function rejectOrder(string $id, ?string $latestUpdate = null): ?array
    {
        if ($id === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'status' => 'Rejected',
                'is_order_accepted_by_admin' => false,
                'is_estimate_approved_by_user' => false,
                'latest_update' => $latestUpdate ?? 'Admin rejected the booking after review.',
            ],
        );
    }

    public function sendEstimate(string $id, string $amount, ?string $latestUpdate = null): ?array
    {
        if ($id === '' || $amount === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'amount' => $amount,
                'status' => 'Estimate Sent',
                'is_order_accepted_by_admin' => true,
                'is_estimate_approved_by_user' => false,
                'latest_update' => $latestUpdate ?? 'Admin shared the service estimate for customer approval.',
            ],
        );
    }

    public function approveEstimate(string $id, ?string $latestUpdate = null): ?array
    {
        if ($id === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'status' => 'Estimate Approved',
                'is_estimate_approved_by_user' => true,
                'latest_update' => $latestUpdate ?? 'Customer approved the estimate. Technician can now be assigned.',
            ],
        );
    }

    public function rejectEstimate(string $id, ?string $latestUpdate = null): ?array
    {
        if ($id === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'amount' => 'Pending admin estimate',
                'status' => 'Estimate Rejected',
                'is_estimate_approved_by_user' => false,
                'latest_update' => $latestUpdate ?? 'Customer rejected the estimate and requested a revised quote.',
            ],
        );
    }

    public function assignTechnician(string $id, string $technician, ?string $latestUpdate = null): ?array
    {
        if ($id === '' || $technician === '') {
            return null;
        }

        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [
                ...$booking,
                'technician' => $technician,
                'latest_update' => $latestUpdate ?? "Technician {$technician} assigned by admin.",
            ],
        );
    }

    public function cancel(string $id): ?array
    {
        return $this->bookings->update(
            $id,
            static fn (array $booking): array => [...$booking, 'status' => 'Cancelled', 'latest_update' => 'Booking cancelled by customer.'],
        );
    }
}
