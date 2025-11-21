<?php

add_action( 'rest_api_init', 'register_custom_forgot_password_route' );

function custom_forgot_password(WP_REST_Request $request) {
    $email = sanitize_email($request->get_param('email'));
    if (!email_exists($email)) {
        return new WP_REST_Response(['message' => 'Email not found...'], 404);
    }
    $user = get_user_by('email', $email);
    $result = retrieve_password( $user->user_login );
    if (is_wp_error($result)) {
        return new WP_REST_Response(['message' => 'Error generating reset key'], 500);
    }    
    return new WP_REST_Response(['message' => 'If the email exists, check your inbox'], 200);
}

function register_custom_forgot_password_route(){
    register_rest_route(
        'custom/v1',
        '/account/forgot-password',
        array(
            'methods' => 'POST',
            'callback' => 'custom_forgot_password',
            'args' => array(
               'email' => array(
                   'default' => '',
               ),
            ),
        )
    );
}
