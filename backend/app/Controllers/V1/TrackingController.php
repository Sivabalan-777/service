<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\TrackingService;
use Core\Request;
use Core\Response;

final class TrackingController
{
    public function __construct(private readonly TrackingService $tracking = new TrackingService())
    {
    }

    public function show(Request $request): never
    {
        $data = $this->tracking->forBooking((string) $request->query('booking_id', ''));
        $data ? Response::success($data) : Response::error('Tracking not found', 404);
    }

    public function technicianContact(Request $request): never
    {
        Response::success([
            'technician' => 'Rahul Sharma',
            'phone' => '+91 9876500000',
            'status' => 'Available',
        ]);
    }
}
