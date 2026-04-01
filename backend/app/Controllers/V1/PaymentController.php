<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\PaymentService;
use Core\Request;
use Core\Response;

final class PaymentController
{
    public function __construct(private readonly PaymentService $payments = new PaymentService())
    {
    }

    public function history(Request $request): never
    {
        Response::success($this->payments->history());
    }

    public function create(Request $request): never
    {
        Response::success($this->payments->create($request->input()), 'Payment initiated', 201);
    }

    public function verify(Request $request): never
    {
        $payment = $this->payments->verify((string) $request->input('booking_id', ''));
        $payment ? Response::success($payment, 'Payment verified') : Response::error('Booking not found', 404);
    }

    public function invoice(Request $request): never
    {
        $invoice = $this->payments->invoice((string) $request->query('booking_id', ''));
        $invoice ? Response::success($invoice) : Response::error('Invoice not found', 404);
    }

    public function refund(Request $request): never
    {
        Response::success($this->payments->refund($request->input()), 'Refund request created', 201);
    }
}
