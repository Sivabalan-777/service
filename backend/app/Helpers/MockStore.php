<?php
declare(strict_types=1);

namespace App\Helpers;

final class MockStore
{
    public static function boot(): void
    {
        if (isset($_SESSION['mock_backend'])) {
            return;
        }

        $_SESSION['mock_backend'] = [
            'users' => [
                ['id' => 1, 'name' => 'Alex Johnson', 'email' => 'user@gmail.com', 'role' => 'user', 'phone' => '9876543210'],
                ['id' => 900, 'name' => 'Service Admin', 'email' => 'admin@gmail.com', 'role' => 'admin', 'phone' => '9000000000'],
            ],
            'technicians' => [
                ['id' => 1, 'name' => 'Rahul Sharma', 'status' => 'Online', 'jobs' => 3],
                ['id' => 2, 'name' => 'Anita Verma', 'status' => 'Online', 'jobs' => 2],
                ['id' => 3, 'name' => 'Vikram Joshi', 'status' => 'Busy', 'jobs' => 1],
            ],
            'bookings' => [
                [
                    'id' => '#MS-2041',
                    'user_id' => 1,
                    'device' => 'iPhone 14 Pro',
                    'mobile_model' => 'A2890',
                    'issue' => 'Screen Damage',
                    'service_mode' => 'Pickup',
                    'slot' => 'March 29, 10:30 AM',
                    'description' => 'Display assembly removed and replacement underway.',
                    'amount' => 'Rs 2499',
                    'status' => 'Repairing',
                    'address' => '22 Lake View Road, Chennai',
                    'technician' => 'Rahul Sharma',
                    'latest_update' => 'Display assembly removed and replacement underway.',
                    'is_paid' => true,
                    'is_order_accepted_by_admin' => true,
                    'is_estimate_approved_by_user' => true,
                ],
                [
                    'id' => '#MS-2042',
                    'user_id' => 1,
                    'device' => 'OnePlus 11',
                    'mobile_model' => 'CPH2449',
                    'issue' => 'Battery Drain',
                    'service_mode' => 'Pickup',
                    'slot' => 'March 30, 2:00 PM',
                    'description' => 'Admin shared an estimate and is waiting for customer approval.',
                    'amount' => 'Rs 1999',
                    'status' => 'Estimate Sent',
                    'address' => '22 Lake View Road, Chennai',
                    'technician' => 'Anita Verma',
                    'latest_update' => 'Admin shared an estimate and is waiting for customer approval.',
                    'is_paid' => false,
                    'is_order_accepted_by_admin' => true,
                    'is_estimate_approved_by_user' => false,
                ],
            ],
            'payments' => [
                ['id' => 'PAY-1001', 'booking_id' => '#MS-2041', 'amount' => 'Rs 2499', 'status' => 'Success', 'method' => 'UPI'],
            ],
            'notifications' => [
                ['id' => 1, 'title' => 'Estimate Sent', 'message' => 'Estimate sent for #MS-2042', 'read' => false],
                ['id' => 2, 'title' => 'Repair Update', 'message' => '#MS-2041 is in progress', 'read' => false],
            ],
            'support_tickets' => [
                ['id' => 'TKT-3001', 'user_id' => 1, 'category' => 'Booking', 'status' => 'Open', 'priority' => 'High', 'message' => 'Need earlier pickup slot'],
            ],
            'support_messages' => [
                ['ticket_id' => 'TKT-3001', 'sender' => 'user', 'message' => 'Need earlier pickup slot'],
                ['ticket_id' => 'TKT-3001', 'sender' => 'admin', 'message' => 'We are checking available technician slots.'],
            ],
            'reviews' => [
                ['id' => 1, 'booking_id' => '#MS-2041', 'rating' => 5, 'comment' => 'Very smooth service'],
            ],
            'saved_devices' => [
                ['id' => 1, 'user_id' => 1, 'name' => 'iPhone 14 Pro'],
                ['id' => 2, 'user_id' => 1, 'name' => 'OnePlus 11'],
            ],
            'addresses' => [
                ['id' => 1, 'user_id' => 1, 'label' => 'Home', 'address' => '22 Lake View Road, Chennai'],
            ],
            'settings' => [
                'notifications' => true,
                'email_updates' => true,
                'theme' => 'dark',
            ],
        ];
    }

    public static function all(string $key): array
    {
        return $_SESSION['mock_backend'][$key] ?? [];
    }

    public static function set(string $key, array $value): void
    {
        $_SESSION['mock_backend'][$key] = $value;
    }

    public static function append(string $key, array $item): array
    {
        $items = self::all($key);
        $items[] = $item;
        self::set($key, $items);

        return $item;
    }
}
