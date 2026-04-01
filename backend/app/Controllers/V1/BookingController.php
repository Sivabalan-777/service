<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\BookingService;
use Core\Request;
use Core\Response;

final class BookingController
{
    private $bookings;

    public function __construct()
    {
        $this->bookings = new BookingService();
    }

    public function index(Request $request)
    {
        Response::success($this->bookings->index());
    }

    public function show(Request $request)
    {
        $booking = $this->bookings->show((string) $request->query('id', ''));
        $booking ? Response::success($booking) : Response::error('Booking not found', 404);
    }

    public function create(Request $request)
    {
        Response::success($this->bookings->create($request->input()), 'Booking created', 201);
    }

    public function updateStatus(Request $request)
    {
        $booking = $this->bookings->updateStatus(
            (string) $request->input('id', ''),
            (string) $request->input('status', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Booking status updated')
            : Response::error('Booking not found', 404);
    }

    public function acceptOrder(Request $request)
    {
        $booking = $this->bookings->acceptOrder(
            (string) $request->input('id', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Order accepted')
            : Response::error('Booking not found', 404);
    }

    public function rejectOrder(Request $request)
    {
        $booking = $this->bookings->rejectOrder(
            (string) $request->input('id', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Order rejected')
            : Response::error('Booking not found', 404);
    }

    public function sendEstimate(Request $request)
    {
        $booking = $this->bookings->sendEstimate(
            (string) $request->input('id', ''),
            (string) $request->input('amount', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Estimate sent')
            : Response::error('Booking not found', 404);
    }

    public function approveEstimate(Request $request)
    {
        $booking = $this->bookings->approveEstimate(
            (string) $request->input('id', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Estimate approved')
            : Response::error('Booking not found', 404);
    }

    public function rejectEstimate(Request $request)
    {
        $booking = $this->bookings->rejectEstimate(
            (string) $request->input('id', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Estimate rejected')
            : Response::error('Booking not found', 404);
    }

    public function assignTechnician(Request $request)
    {
        $booking = $this->bookings->assignTechnician(
            (string) $request->input('id', ''),
            (string) $request->input('technician', ''),
            $request->input('latest_update')
        );

        $booking
            ? Response::success($booking, 'Technician assigned')
            : Response::error('Booking not found', 404);
    }

    public function cancel(Request $request)
    {
        $booking = $this->bookings->cancel((string) $request->input('id', ''));
        $booking ? Response::success($booking, 'Booking cancelled') : Response::error('Booking not found', 404);
    }
}
