<?php
declare(strict_types=1);

namespace App\Repositories;

use Core\Database;
use PDO;

final class BookingRepository
{
    private $db;

    public function __construct()
    {
        $this->db = Database::connection();
    }

    public function all(): array
    {
        $stmt = $this->db->query(
            'SELECT
                b.id,
                b.booking_code AS booking_code,
                b.user_id,
                u.name AS customer_name,
                u.email AS customer_email,
                u.phone AS customer_phone,
                b.device_name AS device,
                b.mobile_model,
                b.issue_title AS issue,
                b.service_mode,
                DATE_FORMAT(b.scheduled_at, "%M %e, %h:%i %p") AS slot,
                b.description,
                CONCAT("Rs ", TRIM(TRAILING ".00" FROM b.amount)) AS amount,
                b.status,
                CONCAT_WS(", ", a.address_line, a.city) AS address,
                COALESCE(t.name, "Awaiting assignment") AS technician,
                b.latest_update,
                b.is_paid,
                b.is_order_accepted_by_admin,
                b.is_estimate_approved_by_user
             FROM bookings b
             LEFT JOIN users u ON u.id = b.user_id
             LEFT JOIN addresses a ON a.id = b.address_id
             LEFT JOIN technicians t ON t.id = b.technician_id
             ORDER BY b.id DESC'
        );

        $rows = $stmt->fetchAll();
        return array_map([$this, 'mapBooking'], $rows);
    }

    public function find(string $id): ?array
    {
        $stmt = $this->db->prepare(
            'SELECT
                b.id,
                b.booking_code AS booking_code,
                b.user_id,
                u.name AS customer_name,
                u.email AS customer_email,
                u.phone AS customer_phone,
                b.device_name AS device,
                b.mobile_model,
                b.issue_title AS issue,
                b.service_mode,
                DATE_FORMAT(b.scheduled_at, "%M %e, %h:%i %p") AS slot,
                b.description,
                CONCAT("Rs ", TRIM(TRAILING ".00" FROM b.amount)) AS amount,
                b.status,
                CONCAT_WS(", ", a.address_line, a.city) AS address,
                COALESCE(t.name, "Awaiting assignment") AS technician,
                b.latest_update,
                b.is_paid,
                b.is_order_accepted_by_admin,
                b.is_estimate_approved_by_user
             FROM bookings b
             LEFT JOIN users u ON u.id = b.user_id
             LEFT JOIN addresses a ON a.id = b.address_id
             LEFT JOIN technicians t ON t.id = b.technician_id
             WHERE b.booking_code = :booking_code
             LIMIT 1'
        );

        $stmt->execute([
            'booking_code' => $id,
        ]);

        $row = $stmt->fetch();
        return $row ? $this->mapBooking($row) : null;
    }

    public function create(array $payload): array
    {
        $stmt = $this->db->prepare(
            'INSERT INTO bookings (
                booking_code,
                user_id,
                address_id,
                technician_id,
                device_name,
                mobile_model,
                issue_title,
                service_mode,
                scheduled_at,
                description,
                amount,
                status,
                latest_update,
                is_paid,
                is_order_accepted_by_admin,
                is_estimate_approved_by_user
            ) VALUES (
                :booking_code,
                :user_id,
                :address_id,
                :technician_id,
                :device_name,
                :mobile_model,
                :issue_title,
                :service_mode,
                :scheduled_at,
                :description,
                :amount,
                :status,
                :latest_update,
                :is_paid,
                :is_order_accepted_by_admin,
                :is_estimate_approved_by_user
            )'
        );

        $stmt->execute([
            'booking_code' => $payload['id'],
            'user_id' => $payload['user_id'] ?? 8,
            'address_id' => $payload['address_id'] ?? null,
            'technician_id' => $payload['technician_id'] ?? null,
            'device_name' => $payload['device'] ?? 'Unknown Device',
            'mobile_model' => $payload['mobile_model'] ?? null,
            'issue_title' => $payload['issue'] ?? 'General Issue',
            'service_mode' => $payload['service_mode'] ?? 'Pickup',
            'scheduled_at' => $payload['scheduled_at'] ?? date('Y-m-d H:i:s'),
            'description' => $payload['description'] ?? null,
            'amount' => $this->normalizeAmount($payload['amount'] ?? '0'),
            'status' => $payload['status'] ?? 'Booked',
            'latest_update' => $payload['latest_update'] ?? 'Booking created successfully.',
            'is_paid' => !empty($payload['is_paid']) ? 1 : 0,
            'is_order_accepted_by_admin' => !empty($payload['is_order_accepted_by_admin']) ? 1 : 0,
            'is_estimate_approved_by_user' => !empty($payload['is_estimate_approved_by_user']) ? 1 : 0,
        ]);

        return $this->find((string) $payload['id']) ?? [];
    }

    public function update(string $id, callable $callback): ?array
    {
        $existing = $this->find($id);
        if ($existing === null) {
            return null;
        }

        $updated = $callback($existing);

        $stmt = $this->db->prepare(
            'UPDATE bookings
             SET status = :status,
                 latest_update = :latest_update,
                 amount = :amount,
                 technician_id = COALESCE(
                    (SELECT id FROM technicians WHERE name = :technician_name LIMIT 1),
                    technician_id
                 ),
                 is_paid = :is_paid,
                 is_order_accepted_by_admin = :is_order_accepted_by_admin,
                 is_estimate_approved_by_user = :is_estimate_approved_by_user
             WHERE booking_code = :booking_code'
        );

        $stmt->execute([
            'status' => $updated['status'] ?? $existing['status'],
            'latest_update' => $updated['latest_update'] ?? $existing['latest_update'],
            'amount' => $this->normalizeAmount($updated['amount'] ?? $existing['amount']),
            'technician_name' => $updated['technician'] ?? $existing['technician'],
            'is_paid' => !empty($updated['is_paid']) ? 1 : 0,
            'is_order_accepted_by_admin' => !empty($updated['is_order_accepted_by_admin']) ? 1 : 0,
            'is_estimate_approved_by_user' => !empty($updated['is_estimate_approved_by_user']) ? 1 : 0,
            'booking_code' => $id,
        ]);

        return $this->find($id);
    }

    private function mapBooking(array $row): array
    {
        return [
            'id' => $row['booking_code'] ?? '',
            'user_id' => (int) ($row['user_id'] ?? 0),
            'customer_name' => $row['customer_name'] ?? '',
            'customer_email' => $row['customer_email'] ?? '',
            'customer_phone' => $row['customer_phone'] ?? '',
            'device' => $row['device'] ?? '',
            'mobile_model' => $row['mobile_model'] ?? '',
            'issue' => $row['issue'] ?? '',
            'service_mode' => $row['service_mode'] ?? 'Pickup',
            'slot' => $row['slot'] ?? '',
            'description' => $row['description'] ?? '',
            'amount' => $row['amount'] ?? 'Rs 0',
            'status' => $row['status'] ?? 'Booked',
            'address' => $row['address'] ?? 'Address pending',
            'technician' => $row['technician'] ?? 'Awaiting assignment',
            'latest_update' => $row['latest_update'] ?? '',
            'is_paid' => !empty($row['is_paid']),
            'is_order_accepted_by_admin' => !empty($row['is_order_accepted_by_admin']),
            'is_estimate_approved_by_user' => !empty($row['is_estimate_approved_by_user']),
        ];
    }

    private function normalizeAmount(string $amount): float
    {
        $value = preg_replace('/[^0-9.]/', '', $amount);
        return (float) ($value !== '' ? $value : '0');
    }
}
