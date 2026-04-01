<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class UserRepository
{
    public function all(): array
    {
        return MockStore::all('users');
    }

    public function findByEmail(string $email): ?array
    {
        foreach ($this->all() as $user) {
            if (($user['email'] ?? '') === $email) {
                return $user;
            }
        }

        return null;
    }

    public function create(array $payload): array
    {
        $users = $this->all();
        $payload['id'] = count($users) + 1;
        return MockStore::append('users', $payload);
    }
}
