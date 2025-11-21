<?php

function custom_event_registration($request) {
    $event_id = $request->get_param('event_id');
    $user_id = get_current_user_id();

    if (!$user_id) {
        return new WP_Error('not_logged_in', 'Utente non autenticato', ['status' => 401]);
    }

    if (!pmpro_hasMembershipLevel('required_level', $user_id)) {
        return new WP_Error('no_permission', 'Accesso negato', ['status' => 403]);
    }

    $registration_id = mec_add_booking($event_id, ['user_id' => $user_id]);

    if ($registration_id) {
        return rest_ensure_response(['message' => 'Registrazione completata', 'registration_id' => $registration_id]);
    } else {
        return new WP_Error('registration_failed', 'Registrazione fallita', ['status' => 500]);
    }
}

add_action('rest_api_init', function () {
    register_rest_route('custom/v1', '/register-event', [
        'methods' => 'POST',
        'callback' => 'custom_event_registration',
        'permission_callback' => function () {
            return is_user_logged_in();
        },
    ]);
});
$required_membership_level = 'Jet Queen - Ultimate Passport';