#version 150

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;
uniform sampler2D Sampler2;
uniform sampler2D Sampler3;
uniform vec2 ScreenSize;
uniform float GameTime;
uniform vec2 DepthRange;

in vec2 texCoord;

out vec4 fragColor;

const vec3 ENEMY_EDGE = vec3(0.92, 0.15, 0.17);
const vec3 ENEMY_FILL = vec3(0.80, 0.92, 0.94);
const vec3 DEVICE_EDGE = vec3(0.98, 0.86, 0.10);
const vec3 TRAP_EDGE = vec3(1.0, 0.50, 0.08);
const float HOLO_TINT = 0.3;
const float HOLO_ALPHA = 0.9;
const float RAIN_ALPHA = 0.8;
const float RAIN_DENSITY = 0.8;
const float RAIN_LENGTH = 0.55;
const float SECONDS_PER_DAY = 1200.0;
const float TAU_EIGHTH = 0.785398;
const float HIDDEN_BLOCKS = 0.05;
const float HAND_DEPTH = 0.6;

float distanceAt(float depth) {
    float near = DepthRange.x, far = DepthRange.y;
    return 2.0 * near * far / (far + near - (depth * 2.0 - 1.0) * (far - near));
}

float hash(float n) {
    return fract(sin(n * 91.3458) * 47453.5453);
}

vec3 lowestAround(vec2 reach) {
    vec3 low = vec3(1.0);
    for (int i = 0; i < 8; i++) {
        float angle = float(i) * TAU_EIGHTH;
        low = min(low, texture(Sampler0, texCoord + vec2(cos(angle), sin(angle)) * reach).rgb);
    }
    return low;
}

void main() {
    vec3 here = step(0.5, texture(Sampler0, texCoord).rgb);
    if (here.r + here.g + here.b == 0.0) discard;
    float scene = texture(Sampler2, texCoord).r;
    if (scene < HAND_DEPTH) discard;
    float width = max(1.0, floor(ScreenSize.y / 540.0));
    vec3 edge = here * (1.0 - step(0.5, lowestAround(width / ScreenSize)));
    if (edge.r > 0.0) {
        fragColor = vec4(ENEMY_EDGE, 1.0);
        return;
    }
    if (here.r > 0.0) {
        if (distanceAt(texture(Sampler1, texCoord).r) <= distanceAt(scene) + HIDDEN_BLOCKS) discard;
        float column = floor(gl_FragCoord.x / (2.0 * width));
        float speed = 2.0 + hash(column) * 3.0;
        float run = gl_FragCoord.y / (10.0 * width) + GameTime * SECONDS_PER_DAY * speed;
        float lit = step(RAIN_DENSITY, hash(column * 7.13 + floor(run)))
                * step(fract(run), RAIN_LENGTH)
                * step(mod(gl_FragCoord.x, 2.0 * width), width);
        vec3 holo = mix(texture(Sampler3, texCoord).rgb, ENEMY_FILL, HOLO_TINT);
        fragColor = vec4(mix(holo, ENEMY_EDGE, lit), mix(HOLO_ALPHA, RAIN_ALPHA, lit));
        return;
    }
    if (edge.g > 0.0) {
        fragColor = vec4(DEVICE_EDGE, 1.0);
        return;
    }
    if (edge.b > 0.0) {
        fragColor = vec4(TRAP_EDGE, 1.0);
        return;
    }
    discard;
}
