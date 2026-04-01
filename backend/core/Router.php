<?php
declare(strict_types=1);

namespace Core;

final class Router
{
    private array $routes = [];

    public function get(string $path, callable|array $handler): void
    {
        $this->add('GET', $path, $handler);
    }

    public function post(string $path, callable|array $handler): void
    {
        $this->add('POST', $path, $handler);
    }

    public function put(string $path, callable|array $handler): void
    {
        $this->add('PUT', $path, $handler);
    }

    public function patch(string $path, callable|array $handler): void
    {
        $this->add('PATCH', $path, $handler);
    }

    private function add(string $method, string $path, callable|array $handler): void
    {
        $this->routes[$method][rtrim($path, '/') ?: '/'] = $handler;
    }

    public function dispatch(Request $request): void
    {
        if ($request->method() === 'OPTIONS') {
            Response::success([], 'Preflight response');
        }

        $handler = $this->routes[$request->method()][$request->path()] ?? null;
        if ($handler === null) {
            Response::error('Route not found', 404);
        }

        if (is_callable($handler)) {
            $handler($request);
            return;
        }

        [$class, $method] = $handler;
        (new $class())->{$method}($request);
    }
}
