#version 410 core

#define PI 3.14159265359

layout(std140) uniform Uniforms {
    float u_time;
    vec2 u_resolution;
};

out vec4 f_color;

float plot(vec2 st, float pct) {
    return smoothstep(pct - 0.02, pct, st.y) - smoothstep(pct, pct + 0.02, st.y);
}

float m_center_x;
float m_center_y;
float m_d_radius;

bool is_perpendicular(
    float pt1x, float pt1y,
    float pt2x, float pt2y,
    float pt3x, float pt3y
) {
    // check the given point are perpendicular to x or y axis
    float y_delta_a = pt2y - pt1y;
    float x_delta_a = pt2x - pt1x;
    float y_delta_b = pt3y - pt2y;
    float x_delta_b = pt3x - pt2x;
    float epsilon = 0.000001;

    // checking whether the line of the two pts are vertical
    if (abs(x_delta_a) <= epsilon && abs(y_delta_b) <= epsilon) {
        return false;
    }
    if (abs(y_delta_a) <= epsilon) {
        return true;
    }
    if (abs(y_delta_b) <= epsilon) {
        return true;
    }
    if (abs(x_delta_a) <= epsilon) {
        return true;
    }
    if (abs(x_delta_b) <= epsilon) {
        return true;
    }
    return false;
}

void calc_circle_from_3_points(
    float pt1x, float pt1y,
    float pt2x, float pt2y,
    float pt3x, float pt3y
) {
    float y_delta_a = pt2y - pt1y;
    float x_delta_a = pt2x - pt1x;
    float y_delta_b = pt3y - pt2y;
    float x_delta_b = pt3x - pt2x;
    float epsilon = 0.000001;

    if (abs(x_delta_a) <= epsilon && abs(y_delta_b) <= epsilon) {
        m_center_x = 0.5 * (pt2x + pt3x);
        m_center_y = 0.5 * (pt1y + pt2y);
        m_d_radius = sqrt((m_center_x - pt1x) * (m_center_x - pt1x) + (m_center_y - pt1y) * (m_center_y - pt1y));
        return;
    }

    // is_pernendicular() assure that x_delta(s) are not zero
    float a_slope = y_delta_a / x_delta_a;
    float b_slope = y_delta_b / x_delta_b;
    // checking whether the given points are colinear
    if (abs(a_slope - b_slope) <= epsilon) {
        return;
    }

    // calc center
    m_center_x = (
        a_slope * b_slope * (pt1y - pt3y) +
            b_slope * (pt1x + pt2x) -
            a_slope * (pt2x + pt3x)) / (2 * (b_slope - a_slope));
    m_center_y = -1 * (m_center_x - (pt1x + pt2x) / 2) / a_slope + (pt1y + pt2y) / 2;
    m_d_radius = sqrt((m_center_x - pt1x) * (m_center_x - pt1x) + (m_center_y - pt1y) * (m_center_y - pt1y));
}

float circular_arc_through_a_point(float x, float a, float b) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;
    float min_param_b = 0.0 + epsilon;
    float max_param_b = 1.0 - epsilon;

    a = min(max_param_a, max(min_param_a, a));
    b = min(max_param_b, max(min_param_b, b));
    x = min(1.0 - epsilon, max(0.0 + epsilon, x));

    float pt1x = 0;
    float pt1y = 0;
    float pt2x = a;
    float pt2y = b;
    float pt3x = 1;
    float pt3y = 1;

    if (!is_perpendicular(pt1x, pt1y, pt2x, pt2y, pt3x, pt3y)) {
        calc_circle_from_3_points(pt1x, pt1y, pt2x, pt2y, pt3x, pt3y);
    } else if (!is_perpendicular(pt1x, pt1y, pt3x, pt3y, pt2x, pt2y)) {
        calc_circle_from_3_points(pt1x, pt1y, pt3x, pt3y, pt2x, pt2y);
    } else if (!is_perpendicular(pt2x, pt2y, pt1x, pt1y, pt3x, pt3y)) {
        calc_circle_from_3_points(pt2x, pt2y, pt1x, pt1y, pt3x, pt3y);
    } else if (!is_perpendicular(pt2x, pt2y, pt3x, pt3y, pt1x, pt1y)) {
        calc_circle_from_3_points(pt2x, pt2y, pt3x, pt3y, pt1x, pt1y);
    } else if (!is_perpendicular(pt3x, pt3y, pt2x, pt2y, pt1x, pt1y)) {
        calc_circle_from_3_points(pt3x, pt3y, pt2x, pt2y, pt1x, pt1y);
    } else if (!is_perpendicular(pt3x, pt3y, pt1x, pt1y, pt2x, pt2y)) {
        calc_circle_from_3_points(pt3x, pt3y, pt1x, pt1y, pt2x, pt2y);
    } else {
        return 0;
    }

    //constrain
    if (m_center_x > 0 && m_center_x < 1) {
        if (a < m_center_x) {
            m_center_x = 1;
            m_center_y = 0;
            m_d_radius = 1;
        } else {
            m_center_x = 0;
            m_center_y = 1;
            m_d_radius = 1;
        }
    }

    float y = 0;
    if (x >= m_center_x) {
        y = m_center_y - sqrt(m_d_radius * m_d_radius - (x - m_center_x) * (x - m_center_x));
    } else {
        y = m_center_y + sqrt(m_d_radius * m_d_radius - (x - m_center_x) * (x - m_center_x));
    }

    return y;
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = circular_arc_through_a_point(st.x, 0.787, 0.48);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
