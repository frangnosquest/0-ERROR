#if defined(VERTEX) || __VERSION__ > 100 || defined(GL_FRAGMENT_PRECISION_HIGH)
	#define MY_HIGHP_OR_MEDIUMP highp
#else
	#define MY_HIGHP_OR_MEDIUMP mediump
#endif

extern MY_HIGHP_OR_MEDIUMP vec2 dream;
extern MY_HIGHP_OR_MEDIUMP number dissolve;
extern MY_HIGHP_OR_MEDIUMP number time;
extern MY_HIGHP_OR_MEDIUMP vec4 texture_details;
extern MY_HIGHP_OR_MEDIUMP vec2 image_details;
extern bool shadow;
extern MY_HIGHP_OR_MEDIUMP vec4 burn_colour_1;
extern MY_HIGHP_OR_MEDIUMP vec4 burn_colour_2;


vec4 dissolve_mask(vec4 tex, vec2 texture_coords, vec2 uv)
{
    if (dissolve < 0.001) {
        return vec4(shadow ? vec3(0.,0.,0.) : tex.xyz, shadow ? tex.a*0.3: tex.a);
    }

    float adjusted_dissolve = (dissolve*dissolve*(3.-2.*dissolve))*1.02 - 0.01; //Adjusting 0.0-1.0 to fall to -0.1 - 1.1 scale so the mask does not pause at extreme values

	float t = time * 10.0 + 2003.;
	vec2 floored_uv = (floor((uv*texture_details.ba)))/max(texture_details.b, texture_details.a);
    vec2 uv_scaled_centered = (floored_uv - 0.5) * 2.3 * max(texture_details.b, texture_details.a);

	vec2 field_part1 = uv_scaled_centered + 50.*vec2(sin(-t / 143.6340), cos(-t / 99.4324));
	vec2 field_part2 = uv_scaled_centered + 50.*vec2(cos( t / 53.1532),  cos( t / 61.4532));
	vec2 field_part3 = uv_scaled_centered + 50.*vec2(sin(-t / 87.53218), sin(-t / 49.0000));

    float field = (1.+ (
        cos(length(field_part1) / 19.483) + sin(length(field_part2) / 33.155) * cos(field_part2.y / 15.73) +
        cos(length(field_part3) / 27.193) * sin(field_part3.x / 21.92) ))/2.;
    vec2 borders = vec2(0.2, 0.8);

    float res = (.5 + .5* cos( (adjusted_dissolve) / 82.612 + ( field + -.5 ) *3.14))
    - (floored_uv.x > borders.y ? (floored_uv.x - borders.y)*(5. + 5.*dissolve) : 0.)*(dissolve)
    - (floored_uv.y > borders.y ? (floored_uv.y - borders.y)*(5. + 5.*dissolve) : 0.)*(dissolve)
    - (floored_uv.x < borders.x ? (borders.x - floored_uv.x)*(5. + 5.*dissolve) : 0.)*(dissolve)
    - (floored_uv.y < borders.x ? (borders.x - floored_uv.y)*(5. + 5.*dissolve) : 0.)*(dissolve);

    if (tex.a > 0.01 && burn_colour_1.a > 0.01 && !shadow && res < adjusted_dissolve + 0.8*(0.5-abs(adjusted_dissolve-0.5)) && res > adjusted_dissolve) {
        if (!shadow && res < adjusted_dissolve + 0.5*(0.5-abs(adjusted_dissolve-0.5)) && res > adjusted_dissolve) {
            tex.rgba = burn_colour_1.rgba;
        } else if (burn_colour_2.a > 0.01) {
            tex.rgba = burn_colour_2.rgba;
        }
    }

    return vec4(shadow ? vec3(0.,0.,0.) : tex.xyz, res > adjusted_dissolve ? (shadow ? tex.a*0.3: tex.a) : .0);
}

float hash(vec2 p)
{
    p = fract(p * vec2(0.1031, 0.1130));
    p += dot(p, p.yx + 33.33);
    return fract((p.x + p.y) * p.x * 17.0);
}

float noise(vec2 p)
{
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(
        mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
        mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x),
        f.y
    );
}

float mist(vec2 p, float t)
{
    float n = noise(p + vec2(t * 0.22, -t * 0.09)) * 0.55;
    n += noise(p * 2.1 + vec2(-t * 0.17, t * 0.13)) * 0.30;
    n += noise(p * 4.3 + vec2(t * 0.11, t * 0.19)) * 0.15;
    return n;
}

vec4 sample_card(Image texture, vec2 uv)
{
    vec2 margin = 0.5 / texture_details.ba;
    vec2 inside = clamp(uv, margin, 1.0 - margin);
    return Texel(texture, (inside + texture_details.xy) * texture_details.ba / image_details);
}

float sparkle(vec2 uv, float t)
{
    vec2 grid = uv * vec2(6.0, 8.0);
    vec2 cell = floor(grid);
    float seed = hash(cell + 7.3);
    vec2 centre = vec2(0.25 + 0.5 * hash(cell + 1.7), 0.25 + 0.5 * hash(cell + 4.1));
    vec2 d = abs(fract(grid) - centre);
    float star = max(0.0, 1.0 - (d.x + d.y) * 5.0 - 40.0 * d.x * d.y);
    float blink = max(0.0, sin(t * (0.6 + seed) + seed * 40.0));
    return step(0.62, seed) * star * blink * blink * blink;
}

vec4 effect( vec4 colour, Image texture, vec2 texture_coords, vec2 screen_coords )
{
    vec2 uv = (((texture_coords)*(image_details)) - texture_details.xy*texture_details.ba)/texture_details.ba;
    float t = dream.y + time * 0.05;

    float border = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
    float calm = smoothstep(0.0, 0.16, border);
    vec2 sway = vec2(
        sin(uv.y * 8.0 + t * 1.1) * 0.013 + sin(uv.y * 19.0 - t * 0.7) * 0.005,
        sin(uv.x * 7.0 + t * 0.9 + dream.x * 0.5) * 0.007
    ) * calm;
    vec2 warped = uv + sway;

    vec4 tex = sample_card(texture, warped);
    float mask = sample_card(texture, uv).a;

    vec2 pixel = 1.0 / texture_details.ba;
    vec3 glow = vec3(0.0);
    float weight = 0.001;
    for (int i = 0; i < 12; i++) {
        float angle = float(i) * 2.39996;
        float radius = 1.0 + float(i) * 0.3;
        vec4 tap = sample_card(texture, warped + vec2(cos(angle), sin(angle)) * radius * pixel);
        glow += tap.rgb * tap.a;
        weight += tap.a;
    }
    glow /= weight;

    vec3 col = mix(tex.rgb, glow, 0.28);
    col = 1.0 - (1.0 - col) * (1.0 - glow * glow * 0.30);

    float lum = dot(col, vec3(0.299, 0.587, 0.114));
    vec3 dusk = vec3(0.29, 0.20, 0.47);
    vec3 haze = mix(vec3(0.95, 0.60, 0.82), vec3(0.67, 0.64, 0.97), 0.5 + 0.5 * sin(uv.y * 3.5 - uv.x * 2.0 + t * 0.5));
    vec3 light = vec3(1.0, 0.96, 0.99);
    vec3 wash = lum < 0.55 ? mix(dusk, haze, lum / 0.55) : mix(haze, light, (lum - 0.55) / 0.45);
    col = mix(col, wash, 0.52);

    float fog = mist(uv * vec2(2.6, 3.4), t);
    float rim = 1.0 - smoothstep(0.0, 0.30, border);
    float veil = smoothstep(0.42, 0.80, fog) * 0.42 + rim * fog * 0.45;
    col = mix(col, vec3(0.97, 0.87, 1.0), clamp(veil, 0.0, 0.7));

    float sheen = sin((uv.x + uv.y * 0.7) * 5.0 - t * 0.8 + fog * 2.5);
    col += vec3(0.10, 0.05, 0.12) * smoothstep(0.75, 1.0, sheen);
    col += vec3(1.0, 0.95, 1.0) * sparkle(uv, t) * 0.9;

    float fade = smoothstep(-0.02, 0.13, border + (fog - 0.5) * 0.10);
    float alpha = mask * mix(0.30, 0.96, fade);

    return dissolve_mask(vec4(clamp(col, 0.0, 1.0), alpha)*colour, texture_coords, uv);
}

extern MY_HIGHP_OR_MEDIUMP vec2 mouse_screen_pos;
extern MY_HIGHP_OR_MEDIUMP float hovering;
extern MY_HIGHP_OR_MEDIUMP float screen_scale;

#ifdef VERTEX
vec4 position( mat4 transform_projection, vec4 vertex_position )
{
    if (hovering <= 0.){
        return transform_projection * vertex_position;
    }
    float mid_dist = length(vertex_position.xy - 0.5*love_ScreenSize.xy)/length(love_ScreenSize.xy);
    vec2 mouse_offset = (vertex_position.xy - mouse_screen_pos.xy)/screen_scale;
    float scale = 0.2*(-0.03 - 0.3*max(0., 0.3-mid_dist))
                *hovering*(length(mouse_offset)*length(mouse_offset))/(2. -mid_dist);

    return transform_projection * vertex_position + vec4(0,0,0,scale);
}
#endif
