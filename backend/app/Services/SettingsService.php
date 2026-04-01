<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\SettingsRepository;

final class SettingsService
{
    public function __construct(private readonly SettingsRepository $settings = new SettingsRepository())
    {
    }

    public function show(): array
    {
        return $this->settings->get();
    }

    public function update(array $payload): array
    {
        return $this->settings->update($payload);
    }
}
