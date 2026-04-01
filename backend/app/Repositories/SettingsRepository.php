<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class SettingsRepository
{
    public function get(): array
    {
        return MockStore::all('settings');
    }

    public function update(array $payload): array
    {
        $settings = [...$this->get(), ...$payload];
        MockStore::set('settings', $settings);
        return $settings;
    }
}
