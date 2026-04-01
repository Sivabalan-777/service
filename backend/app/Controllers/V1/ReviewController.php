<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\ReviewService;
use Core\Request;
use Core\Response;

final class ReviewController
{
    public function __construct(private readonly ReviewService $reviews = new ReviewService())
    {
    }

    public function index(Request $request): never
    {
        Response::success($this->reviews->history());
    }

    public function create(Request $request): never
    {
        Response::success($this->reviews->create($request->input()), 'Review added', 201);
    }
}
