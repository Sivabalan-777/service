<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class TechnicianRepository
{
    public function all(): array
    {
        return MockStore::all('technicians');
    }

    public function find(int $id): ?array
    {
        foreach ($this->all() as $tech) {
            if (($tech['id'] ?? 0) === $id) {
                return $tech;
            }
        }

        return null;
    }
}
