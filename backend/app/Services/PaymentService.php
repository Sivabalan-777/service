<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\BookingRepository;
use App\Repositories\InvoiceRepository;
use App\Repositories\PaymentRepository;
use App\Repositories\RefundRepository;

final class PaymentService
{
    public function __construct(
        private readonly PaymentRepository $payments = new PaymentRepository(),
        private readonly BookingRepository $bookings = new BookingRepository(),
        private readonly InvoiceRepository $invoices = new InvoiceRepository(),
        private readonly RefundRepository $refunds = new RefundRepository(),
    ) {
    }

    public function history(): array
    {
        return $this->payments->all();
    }

    public function create(array $payload): array
    {
        return $this->payments->create([
            'id' => 'PAY-' . (1000 + count($this->payments->all()) + 1),
            'booking_id' => $payload['booking_id'] ?? '',
            'amount' => $payload['amount'] ?? 'Rs 0',
            'status' => 'Initiated',
            'method' => $payload['method'] ?? 'UPI',
        ]);
    }

    public function verify(string $bookingId): ?array
    {
        return $this->bookings->update(
            $bookingId,
            static fn (array $booking): array => [...$booking, 'is_paid' => true, 'latest_update' => 'Payment verified in mock backend.'],
        );
    }

    public function invoice(string $bookingId): ?array
    {
        $booking = $this->bookings->find($bookingId);
        return $booking ? $this->invoices->makeForBooking($booking) : null;
    }

    public function refund(array $payload): array
    {
        return $this->refunds->create($payload);
    }
}
