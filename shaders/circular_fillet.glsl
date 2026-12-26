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

float arc_start_angle;
float arc_end_angle;
float arc_start_x, arc_start_y;
float arc_end_x, arc_end_y;
float arc_center_x, arc_center_y;
float arc_radius;

float line_to_point(float a, float b, float c, float ptx, float pty) {
    float lp = 0.0;
    float d = sqrt(a * a + b * b);
    if (d != 0.0) {
        lp = (a * ptx + b * pty + c) / d;
    }
    return lp;
}

void compute_fillet_parameters(
    float p1x, float p1y,
    float p2x, float p2y,
    float p3x, float p3y,
    float p4x, float p4y,
    float r
) {
    float c1 = p2x * p1y - p1x * p2y;
    float a1 = p2y - p1y;
    float b1 = p1x - p2x;
    float c2 = p4x * p3y - p3x * p4y;
    float a2 = p4y - p3y;
    float b2 = p3x - p4x;
    /* parallel or coincident lines */
    if (a1 * b2 == a2 * b1) {
        return;
    }

    float d1, d2;
    float mPx, mPy;
    mPx = (p3x + p4x) / 2.0;
    mPy = (p3y + p4y) / 2.0;
    d1 = line_to_point(a1, b1, c1, mPx, mPy); // find distance p1p2 to p3
    if (d1 == 0.0) {
        return;
    }
    mPx = (p1x + p2x) / 2.0;
    mPy = (p1y + p2y) / 2.0;
    d2 = line_to_point(a2, b2, c2, mPx, mPy); // find distance p3p4 to p2
    if (d2 == 0.0) {
        return;
    }

    float c1p, c2p, d;
    float rr = r;
    if (d1 <= 0.0) {
        rr = -rr;
    }
    c1p = c1 - rr * sqrt(a1 * a1 + b1 * b1); // line parallel l1 at d
    rr = r;
    if (d2 <= 0.0) {
        rr = -rr;
    }
    c2p = c2 - rr * sqrt(a2 * a2 + b2 * b2); // line parallel l2 at d
    d = a1 * b2 - a2 * b1;

    float pCx = (c2p * b1 - c1p * b2) / d; // intersect constructed lines
    float pCy = (c1p * a2 - c2p * a1) / d; // to find center of arc
    float pAx = 0;
    float pAy = 0;
    float pBx = 0;
    float pBy = 0;
    float dP, cP;

    dP = a1 * a1 + b1 * b1; // clip or extend lines as required
    if (dP != 0.0) {
        cP = a1 * pCy - b1 * pCx;
        pAx = (-a1 * c1 - b1 * cP) / dP;
        pAy = (a1 * cP - b1 * c1) / dP;
    }
    dP = a2 * a2 + b2 * b2;
    if (dP != 0.0) {
        cP = a2 * pCy - b2 * pCx;
        pBx = (-a2 * c2 - b2 * cP) / dP;
        pBy = (a2 * cP - b2 * c2) / dP;
    }

    float gv1x = pAx - pCx;
    float gv1y = pAy - pCy;
    float gv2x = pBx - pCx;
    float gv2y = pBy - pCy;

    float arc_start = atan(gv1y, gv1x);
    float arc_angle = 0.0;
    float dd = sqrt((gv1x * gv1x + gv1y * gv1y) * (gv2x * gv2x + gv2y * gv2y));
    if (dd != 0.0) {
        arc_angle = acos((gv1x * gv2x + gv1y * gv2y) / dd);
    }
    float cross_product = gv1x * gv2y - gv2x * gv1y;
    if (cross_product < 0.0) {
        arc_start -= arc_angle;
    }

    float arc1 = arc_start;
    float arc2 = arc_start + arc_angle;
    if (cross_product < 0.0) {
        arc1 = arc_start + arc_angle;
        arc2 = arc_start;
    }

    arc_center_x = pCx;
    arc_center_y = pCy;
    arc_start_angle = arc1;
    arc_end_angle = arc2;
    arc_radius = r;
    arc_start_x = arc_center_x + arc_radius * cos(arc_start_angle);
    arc_start_y = arc_center_y + arc_radius * sin(arc_start_angle);
    arc_end_x = arc_center_x + arc_radius * cos(arc_end_angle);
    arc_end_y = arc_center_y + arc_radius * sin(arc_end_angle);
}

float circular_fillet(float x, float a, float b, float r) {
    float epsilon = 0.00001;

    float min_param_a = 0.0 + epsilon;
    float max_param_a = 1.0 - epsilon;
    float min_param_b = 0.0 + epsilon;
    float max_param_b = 1.0 - epsilon;

    a = max(min_param_a, min(max_param_a, a));
    b = max(min_param_b, min(max_param_b, b));

    compute_fillet_parameters(0, 0, a, b, a, b, 1, 1, r);
    float t = 0;
    float y = 0;
    x = max(0, min(1, x));

    if (x <= arc_start_x) {
        t = x / arc_start_x;
        y = t * arc_start_y;
    } else if (x >= arc_end_x) {
        t = (x - arc_end_x) / (1 - arc_end_x);
        y = arc_end_y + t * (1 - arc_end_y);
    } else {
        if (x >= arc_center_x) {
            y = arc_center_y - sqrt(arc_radius * arc_radius - (x - arc_center_x) * (x - arc_center_x));
        } else {
            y = arc_center_y + sqrt(arc_radius * arc_radius - (x - arc_center_x) * (x - arc_center_x));
        }
    }

    return y;
}

void main() {
    vec2 st = gl_FragCoord.xy / u_resolution;

    float y = circular_fillet(st.x, 0.253, 0.813, 0.25);

    float pct = plot(st, y);

    vec3 color = vec3(y);
    vec3 pct_color = vec3(0.0, 1.0, 0.0);

    color = mix(color, pct_color, pct);

    f_color = vec4(color, 1.0);
}
