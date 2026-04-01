<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\UserRepository;

final class AuthService
{
    public function __construct(private readonly UserRepository $users = new UserRepository())
    {
    }

    public function login(string $email, string $password): array
    {
        $user = $this->users->findByEmail($email);
        if ($user === null) {
            return ['authenticated' => false];
        }

        $token = $user['role'] === 'admin' ? 'demo-token-admin' : 'demo-token-user';

        return [
            'authenticated' => true,
            'token' => $token,
            'user' => $user,
        ];
    }

    public function signup(array $payload): array
    {
        return $this->users->create([
            'name' => $payload['name'],
            'email' => $payload['email'],
            'role' => 'user',
            'phone' => $payload['phone'] ?? '',
        ]);
    }
}
