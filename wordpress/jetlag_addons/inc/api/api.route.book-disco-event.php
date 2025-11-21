<?php

add_action( 'rest_api_init', 'register_book_disco_event_route' );

function book_disco_event(WP_REST_Request $request) {
    $params = $request->get_json_params();
    $event_id = isset($params['event_id']) ? intval($params['event_id']) : 0;
    $phone_number = isset($params['phone_number']) ? sanitize_text_field($params['phone_number']) : '';
    $number_of_guests = isset($params['number_of_guests']) ? intval($params['number_of_guests']) : 0;
    $message = isset($params['message']) ? sanitize_textarea_field($params['message']) : '';

    // Get current user
    $user = wp_get_current_user();
    if (!$user->ID) {
        return new WP_Error('not_logged_in', 'User must be logged in', array('status' => 401));
    }

    // Validate event_id
    if (!$event_id) {
        return new WP_Error('invalid_event_id', 'Valid event ID is required', array('status' => 400));
    }

    // Validate phone number
    if (empty($phone_number)) {
        return new WP_Error('invalid_phone', 'Phone number is required', array('status' => 400));
    }

    // Validate number of guests
    if ($number_of_guests < 0) {
        return new WP_Error('invalid_guests', 'Number of guests must be at least 1', array('status' => 400));
    }

    // Get event info from Modern Events Calendar
    $event = get_post($event_id);
    if (!$event || $event->post_type !== 'mec-events') {
        return new WP_Error('event_not_found', 'Event not found', array('status' => 404));
    }

    // Get MEC event meta data
    $event_meta = get_post_meta($event_id);
    $mec_data = isset($event_meta['mec_fields'][0]) ? unserialize($event_meta['mec_fields'][0]) : array();

    $title = get_the_title($event_id);

    // Prepare message content
    $message_content = !empty($message) ? '<p><strong>Message:</strong> ' . esc_html($message) . '</p>' : '';

    // Send email to the user
    wp_mail(
        $user->user_email,
        'JetLag - Booking Confirmation',
        '<h1>Thank you ' . esc_html($user->display_name) . ' for choosing to fly with Us!</h1>' .
        '<p>We have received your table reservation request, and our ground crew is currently processing it.</p>' .
        '<p>We aim to ensure that your experience with us is as smooth and enjoyable as a first-class flight.</p>' .
        '<p>Our team will review your request and confirm your booking as soon as possible.</p>' .
        '<h2>Reservation Details:</h2>' .
        '<p><strong>Event:</strong> ' . esc_html($title) . '</p>' .
        '<p><strong>Phone:</strong> ' . esc_html($phone_number) . '</p>' .
        '<p><strong>Number of Guests:</strong> ' . esc_html($number_of_guests) . '</p>' .
        (!empty($message) ? '<p><strong>Your Message:</strong> ' . esc_html($message) . '</p>' : '') .
        $message_content .
        '<p>Thank You</p>',
        array('Content-Type: text/html; charset=UTF-8')
    );

    // Send email to admin
    // Build concise admin notification email (no duplicated fields)
    $admin_body = '<h1>New Booking Received</h1>' .
        '<p>A new booking has been made for the following event: ' . esc_html($title) . '</p>' .
        '<h2>Booking Details</h2>' .
        '<p><strong>Booked by:</strong> ' . esc_html($user->display_name) . ' (' . esc_html($user->user_email) . ')</p>' .
        '<p><strong>Phone:</strong> ' . esc_html($phone_number) . '</p>' .
        '<p><strong>Number of Guests:</strong> ' . esc_html($number_of_guests) . '</p>' .
        (!empty($message) ? '<p><strong>Customer Message:</strong> ' . esc_html($message) . '</p>' : '') .
        '<hr>' .
        '<p>This reservation was submitted via ' . esc_html(get_bloginfo('name')) . ' (' . esc_url(home_url()) . ').</p>';

    wp_mail(
        'info@jetlagcrew.com',
        'JetLagCrew - New Booking Received',
        $admin_body,
        array('Content-Type: text/html; charset=UTF-8')
    );

    return array('success' => true, 'message' => 'Booking confirmed and emails sent');
}

function register_book_disco_event_route(){
    register_rest_route(
        'custom/v1',
        '/account/book-disco-event',
        array(
            'methods' => 'POST',
            'callback' => 'book_disco_event',
        )
    );
}
