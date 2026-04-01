<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\BookingRepository;

final class TrackingService
{
    public function __construct(private readonly BookingRepository $bookings = new BookingRepository())
    {
    }

    public function forBooking(string $bookingId): ?array
    {
        $booking = $this->bookings->find($bookingId);
        if ($booking === null) {
            return null;
        }

        return [
            'booking' => $booking,
            'route' => ['Service Center', 'Technician Hub', 'Customer Location'],
            'eta' => '22 mins',
            'distance' => '6.3 km',
        ];
    }
}
