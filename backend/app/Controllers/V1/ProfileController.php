<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\BookingService;
use App\Services\ProfileService;
use Core\Request;
use Core\Response;

final class ProfileController
{
    public function __construct(
        private readonly ProfileService $profile = new ProfileService(),
        private readonly BookingService $bookings = new BookingService(),
    ) {
    }

    public function show(Request $request): never
    {
        Response::success($this->profile->show());
    }

    public function update(Request $request): never
    {
        Response::success($this->profile->update($request->input()), 'Profile updated');
    }

    public function savedDevices(Request $request): never
    {
        Response::success($this->profile->show()['saved_devices'] ?? []);
    }

    public function serviceHistory(Request $request): never
    {
        $history = array_values(array_filter(
            $this->bookings->index(),
            static fn (array $booking): bool => in_array($booking['status'] ?? '', ['Completed', 'Cancelled'], true),
        ));
        Response::success($history);
    }

    public function changePassword(Request $request): never
    {
        Response::success(['changed' => true], 'Password changed in mock backend');
    }
}
