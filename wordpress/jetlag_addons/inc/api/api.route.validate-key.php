<?php

add_action( 'rest_api_init', 'register_custom_validate_key_route' );

function custom_validate_key(WP_REST_Request $request) {
    $key = sanitize_text_field($request->get_param('key'));
    $login = sanitize_text_field($request->get_param('login'));
    if ( empty($key) || empty($login) ) {
        return new WP_REST_Response(['error' => 'Missing required fields'], 400);
    }
    $user = check_password_reset_key( $key, $login );
    if ( ! $user || is_wp_error( $user ) ) {
        return new WP_REST_Response(['error' => 'Invalid or expired reset link'], 400);
    }
    return new WP_REST_Response(['message' => 'Key is valid'], 200);
}

function register_custom_validate_key_route(){
    register_rest_route(
        'custom/v1',
        '/account/validate-key',
        array(
            'methods' => 'GET',
            'callback' => 'custom_validate_key',
            'args' => array(
                'key' => array(
                    'default' => '',
                ),
                'login' => array(
                    'default' => '',
                ),
            ),
        )
    );
}
