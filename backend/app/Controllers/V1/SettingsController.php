<?php
declare(strict_types=1);

namespace App\Controllers\V1;

use App\Services\SettingsService;
use Core\Request;
use Core\Response;

final class SettingsController
{
    public function __construct(private readonly SettingsService $settings = new SettingsService())
    {
    }

    public function show(Request $request): never
    {
        Response::success($this->settings->show());
    }

    public function update(Request $request): never
    {
        Response::success($this->settings->update($request->input()), 'Settings updated');
    }
}
