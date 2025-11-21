<?php

add_action( 'rest_api_init', 'register_custom_reset_password_route' );

function custom_reset_password(WP_REST_Request $request) {
    $params = $request->get_json_params();
    $login = sanitize_text_field($params['login']);
    $password = $params['password'];
    $key = sanitize_text_field($params['key']);
    if (empty($login) || empty($password) || empty($key)) {
        return new WP_REST_Response(['error' => 'Missing required fields'], 400);
    }
    $user = get_user_by('login', $login);
    if (!$user || !check_password_reset_key($key, $user->user_login)) {
        return new WP_REST_Response(['error' => 'Invalid or expired reset link'], 400);
    }
    wp_set_password($password, $user->ID);
    return new WP_REST_Response(['message' => 'Password has been reset'], 200);
}

function register_custom_reset_password_route(){
    register_rest_route(
        'custom/v1',
        '/account/reset-password',
        array(
            'methods' => 'POST',
            'callback' => 'custom_reset_password',
        )
    );
}
