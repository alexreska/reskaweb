<?php

// REST API routes for PMPro membership lookups
// Endpoints:
// GET /custom/v1/level (returns the membership for the current logged-in user)
// GET /custom/v1/levels (returns membership history for the current logged-in user)

add_action('rest_api_init', function () {
    register_rest_route('custom/v1', '/level', array(
        'methods' => 'GET',
        'callback' => 'jetlag_pmpro_get_membership_level_for_user',
        // require an authenticated user
        'permission_callback' => 'is_user_logged_in',
    ));

    register_rest_route('custom/v1', '/levels', array(
        'methods' => 'GET',
        'callback' => 'jetlag_pmpro_get_membership_levels_for_user',
        // require an authenticated user
        'permission_callback' => 'is_user_logged_in',
    ));
});

/**
 * Handler for /level
 * Returns the membership level for a given user_id (or current user if omitted).
 */
function jetlag_pmpro_get_membership_level_for_user($request)
{
    // Always use the current authenticated user
    $current_user = wp_get_current_user();
    if (! $current_user || ! $current_user->ID) {
        return new WP_REST_Response(array(
            'error' => 'unauthorized',
            'message' => 'Authentication required.'
        ), 401);
    }
    $user_id = $current_user->ID;

    // If PMPro function is available, use it. Otherwise attempt to read from user meta.
    if (function_exists('pmpro_getMembershipLevelForUser')) {
        $level = pmpro_getMembershipLevelForUser($user_id);
        if (empty($level)) {
            return new WP_REST_Response(null, 204);
        }

        return new WP_REST_Response($level, 200);
    }

    // Fallback: try user meta keys used by PMPro
    $membership_level = get_user_meta($user_id, 'pmpro_membership_level', true);
    if (!empty($membership_level)) {
        return new WP_REST_Response($membership_level, 200);
    }

    return new WP_REST_Response(null, 204);
}

/**
 * Handler for /levels
 * Returns all membership levels for a given user_id as an object keyed by level id.
 */
function jetlag_pmpro_get_membership_levels_for_user($request)
{
    // Always use the current authenticated user
    $current_user = wp_get_current_user();
    if (! $current_user || ! $current_user->ID) {
        return new WP_REST_Response(array(
            'error' => 'unauthorized',
            'message' => 'Authentication required.'
        ), 401);
    }
    $user_id = $current_user->ID;

    // PMPro stores membership history in pmpro_memberships_users; try to query it if available.
    global $wpdb;
    $table = $wpdb->prefix . 'pmpro_memberships_users';
    $has_table = $wpdb->get_var($wpdb->prepare("SHOW TABLES LIKE %s", $table)) == $table;

    if ($has_table) {
        $rows = $wpdb->get_results($wpdb->prepare(
            "SELECT * FROM $table WHERE user_id = %d ORDER BY id DESC",
            $user_id
        ), ARRAY_A);

        $result = array();
        foreach ($rows as $row) {
            $level_id = isset($row['membership_id']) ? $row['membership_id'] : null;
            if ($level_id === null) continue;
            $result[$level_id] = $row;
        }

        if (empty($result)) {
            return new WP_REST_Response(null, 204);
        }

        return new WP_REST_Response($result, 200);
    }

    // Fallback: attempt to use pmpro_getMembershipLevelsForUser if available
    if (function_exists('pmpro_getMembershipLevelsForUser')) {
        $levels = pmpro_getMembershipLevelsForUser($user_id);
        if (empty($levels)) {
            return new WP_REST_Response(null, 204);
        }

        return new WP_REST_Response($levels, 200);
    }

    return new WP_REST_Response(array(
        'error' => 'pmpro_not_available',
        'message' => 'Paid Memberships Pro tables or functions not available.'
    ), 500);
}
