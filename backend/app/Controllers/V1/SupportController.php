<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\SupportService;
use Core\Request;
use Core\Response;

final class SupportController
{
    public function __construct(private readonly SupportService $support = new SupportService())
    {
    }

    public function index(Request $request): never
    {
        Response::success($this->support->tickets());
    }

    public function show(Request $request): never
    {
        $ticket = $this->support->detail((string) $request->query('id', ''));
        $ticket ? Response::success($ticket) : Response::error('Ticket not found', 404);
    }

    public function create(Request $request): never
    {
        Response::success($this->support->create($request->input()), 'Ticket created', 201);
    }

    public function sendMessage(Request $request): never
    {
        Response::success($this->support->sendMessage($request->input()), 'Message sent', 201);
    }
}
