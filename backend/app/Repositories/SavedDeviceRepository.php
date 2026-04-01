<?php
declare(strict_types=1);

namespace App\Repositories;

use App\Helpers\MockStore;

final class SavedDeviceRepository
{
    public function all(): array
    {
        return MockStore::all('saved_devices');
    }
}
