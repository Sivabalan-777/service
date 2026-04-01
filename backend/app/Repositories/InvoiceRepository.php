<?php
declare(strict_types=1);

namespace App\Repositories;

final class InvoiceRepository
{
    public function makeForBooking(array $booking): array
    {
        return [
            'invoice_id' => 'INV-' . preg_replace('/[^0-9]/', '', $booking['id'] ?? '1000'),
            'booking_id' => $booking['id'] ?? '',
            'amount' => $booking['amount'] ?? 'Rs 0',
            'status' => ($booking['is_paid'] ?? false) ? 'Paid' : 'Pending',
        ];
    }
}
