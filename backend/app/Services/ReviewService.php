<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\ReviewRepository;

final class ReviewService
{
    public function __construct(private readonly ReviewRepository $reviews = new ReviewRepository())
    {
    }

    public function history(): array
    {
        return $this->reviews->all();
    }

    public function create(array $payload): array
    {
        return $this->reviews->create([
            'id' => count($this->reviews->all()) + 1,
            'booking_id' => $payload['booking_id'] ?? '',
            'rating' => (int) ($payload['rating'] ?? 5),
            'comment' => $payload['comment'] ?? '',
        ]);
    }
}
