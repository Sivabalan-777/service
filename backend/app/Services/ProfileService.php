<?php
declare(strict_types=1);

namespace App\Services;

use App\Repositories\AddressRepository;
use App\Repositories\SavedDeviceRepository;
use App\Repositories\UserRepository;

final class ProfileService
{
    public function __construct(
        private readonly UserRepository $users = new UserRepository(),
        private readonly SavedDeviceRepository $savedDevices = new SavedDeviceRepository(),
        private readonly AddressRepository $addresses = new AddressRepository(),
    ) {
    }

    public function show(): array
    {
        return [
            'user' => $this->users->all()[0] ?? [],
            'saved_devices' => $this->savedDevices->all(),
            'addresses' => $this->addresses->all(),
        ];
    }

    public function update(array $payload): array
    {
        return [...($this->users->all()[0] ?? []), ...$payload];
    }
}
