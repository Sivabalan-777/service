SET NAMES utf8mb4;

INSERT INTO users (id, name, email, password_hash, role, phone, emergency_contact, is_active)
VALUES
    (1, 'Alex Johnson', 'user@gmail.com', '$2y$10$exampleUserHashReplaceMe', 'user', '9876543210', '9000011111', 1),
    (2, 'Service Admin', 'admin@gmail.com', '$2y$10$exampleAdminHashReplaceMe', 'admin', '9000000000', NULL, 1);

INSERT INTO admins (user_id, designation, access_level)
VALUES (2, 'Service Operations Lead', 'operations');

INSERT INTO technicians (id, name, email, phone, status, jobs_count, service_zone)
VALUES
    (1, 'Rahul Sharma', 'rahul@example.com', '9000000001', 'Online', 3, 'Chennai City Service Route 3'),
    (2, 'Anita Verma', 'anita@example.com', '9000000002', 'Online', 2, 'Chennai Central Bench Repair'),
    (3, 'Vikram Joshi', 'vikram@example.com', '9000000003', 'Busy', 1, 'Chennai South Delivery Route');

INSERT INTO services (id, name, slug, description, base_price, estimated_hours, is_active)
VALUES
    (1, 'Screen Repair', 'screen-repair', 'Display replacement and testing.', 2499.00, 4, 1),
    (2, 'Battery Replacement', 'battery-replacement', 'Battery replacement and health check.', 1999.00, 2, 1),
    (3, 'General Diagnostics', 'general-diagnostics', 'Inspection and root cause analysis.', 499.00, 1, 1);

INSERT INTO addresses (id, user_id, label, address_line, city, state, postal_code, is_default)
VALUES
    (1, 1, 'Home', '22 Lake View Road', 'Chennai', 'Tamil Nadu', '600001', 1),
    (2, 1, 'Office', '14 Anna Salai', 'Chennai', 'Tamil Nadu', '600002', 0);

INSERT INTO saved_devices (id, user_id, name, brand, model_number)
VALUES
    (1, 1, 'iPhone 14 Pro', 'Apple', 'A2890'),
    (2, 1, 'OnePlus 11', 'OnePlus', 'CPH2449');

INSERT INTO bookings (
    id, booking_code, user_id, service_id, technician_id, address_id, device_name, mobile_model,
    issue_title, service_mode, scheduled_at, description, amount, status, latest_update,
    is_paid, is_order_accepted_by_admin, is_estimate_approved_by_user
)
VALUES
    (
        1, '#MS-2041', 1, 1, 1, 1, 'iPhone 14 Pro', 'A2890',
        'Screen Damage', 'Pickup', '2026-03-29 10:30:00',
        'Display assembly removed and replacement underway.', 2499.00, 'Repairing',
        'Display assembly removed and replacement underway.', 1, 1, 1
    ),
    (
        2, '#MS-2042', 1, 2, 2, 1, 'OnePlus 11', 'CPH2449',
        'Battery Drain', 'Pickup', '2026-03-30 14:00:00',
        'Admin shared an estimate and is waiting for customer approval.', 1999.00, 'Estimate Sent',
        'Admin shared an estimate and is waiting for customer approval.', 0, 1, 0
    );

INSERT INTO booking_status (booking_id, status, message, created_by_type)
VALUES
    (1, 'Booked', 'Booking created successfully.', 'system'),
    (1, 'Accepted', 'Admin accepted the order.', 'admin'),
    (1, 'Repairing', 'Display assembly removed and replacement underway.', 'technician'),
    (2, 'Booked', 'Booking created successfully.', 'system'),
    (2, 'Estimate Sent', 'Admin shared an estimate and is waiting for customer approval.', 'admin');

INSERT INTO payments (id, payment_code, booking_id, amount, status, method, transaction_ref, paid_at)
VALUES
    (1, 'PAY-1001', 1, 2499.00, 'Success', 'UPI', 'TXN-2041001', '2026-03-29 12:15:00');

INSERT INTO invoices (invoice_code, booking_id, payment_id, subtotal, tax, total, issued_at)
VALUES
    ('INV-1001', 1, 1, 2499.00, 0.00, 2499.00, '2026-03-29 12:20:00');

INSERT INTO notifications (user_id, title, message, category, target_type, target_id, is_read)
VALUES
    (1, 'Booking Confirmed', 'Your repair request #MS-2041 has been created.', 'Booking', 'booking', '#MS-2041', 0),
    (1, 'Technician Assigned', 'Rahul Sharma is assigned to your pickup.', 'Service', 'tracking', '#MS-2041', 0),
    (1, 'Payment Success', 'Your payment for screen replacement was successful.', 'Payment', 'invoice', '#MS-2041', 1),
    (1, 'Support Ticket Updated', 'Support replied to ticket TCK-301.', 'Support', 'ticket', 'TCK-301', 1);

INSERT INTO support_tickets (id, ticket_code, user_id, booking_id, category, message, status, priority)
VALUES
    (1, 'TCK-301', 1, 1, 'Repair', 'Need an update on technician arrival time.', 'Open', 'High');

INSERT INTO support_messages (ticket_id, sender_type, sender_name, message)
VALUES
    (1, 'user', 'Alex Johnson', 'Need an update on technician arrival time.'),
    (1, 'admin', 'Support Team', 'We are checking with the assigned technician and will update you shortly.');

INSERT INTO reviews (booking_id, user_id, rating, comment)
VALUES
    (1, 1, 5, 'Very smooth service');

INSERT INTO app_settings (user_id, notifications_enabled, email_updates_enabled, dark_theme_enabled, biometric_lock_enabled)
VALUES
    (1, 1, 1, 1, 0);
