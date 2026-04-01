<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\AuthService;
use Core\Request;
use Core\Response;
use Core\Validator;

final class AuthController
{
    public function __construct(private readonly AuthService $auth = new AuthService())
    {
    }

    public function login(Request $request): never
    {
        $errors = Validator::required($request->input(), ['email', 'password']);
        if ($errors !== []) {
            Response::error('Validation failed', 422, $errors);
        }

        $result = $this->auth->login((string) $request->input('email'), (string) $request->input('password'));
        if (!($result['authenticated'] ?? false)) {
            Response::error('Invalid credentials', 401);
        }

        Response::success($result, 'Login successful');
    }

    public function signup(Request $request): never
    {
        $errors = Validator::required($request->input(), ['name', 'email']);
        if ($errors !== []) {
            Response::error('Validation failed', 422, $errors);
        }

        Response::success($this->auth->signup($request->input()), 'Signup successful', 201);
    }

    public function forgotPassword(Request $request): never
    {
        Response::success(['email' => $request->input('email')], 'Password reset link simulated');
    }

    public function resetPassword(Request $request): never
    {
        Response::success(['status' => 'reset'], 'Password reset simulated');
    }
}
