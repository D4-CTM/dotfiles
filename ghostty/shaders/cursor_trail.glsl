// Cursor trail, approximating kitty's:
//   cursor_trail 5
//   cursor_trail_decay 0.1 0.4
// When the cursor jumps (more than ~2 cells), a tapered smear follows it
// from the old position to the new one and fades out.

const float DECAY_FAST = 0.1;  // seconds: trail tail catches up quickly...
const float DECAY_SLOW = 0.4;  // ...and is fully gone by this time
const float MIN_JUMP_CELLS = 2.0;
const float OPACITY = 0.85;

vec2 cursorCenter(vec4 c) {
    // xy is the top-left (-X, +Y) corner in pixels; zw is the size
    return vec2(c.x + c.z * 0.5, c.y - c.w * 0.5);
}

float easeOutCubic(float t) {
    float u = 1.0 - t;
    return 1.0 - u * u * u;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 base = texture(iChannel0, fragCoord / iResolution.xy);
    fragColor = base;

    if (iFocus == 0) return;

    vec2 cur  = cursorCenter(iCurrentCursor);
    vec2 prev = cursorCenter(iPreviousCursor);
    float cellW = max(iCurrentCursor.z, 1.0);
    if (length(cur - prev) < cellW * MIN_JUMP_CELLS) return;

    float elapsed = iTime - iTimeCursorChange;
    if (elapsed >= DECAY_SLOW) return;

    // Tail moves toward the cursor fast at first, then eases in.
    float tailT = easeOutCubic(clamp(elapsed / DECAY_FAST, 0.0, 1.0) * 0.6
                             + clamp(elapsed / DECAY_SLOW, 0.0, 1.0) * 0.4);
    vec2 tail = mix(prev, cur, tailT);

    // Distance to a segment tail->cur, tapering from thin (tail) to full (head).
    vec2 pa = fragCoord - tail;
    vec2 ba = cur - tail;
    float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-4), 0.0, 1.0);
    float halfW = min(iCurrentCursor.z, iCurrentCursor.w) * 0.5;
    float d = length(pa - ba * h) - halfW * mix(0.3, 1.0, h);

    float fade = 1.0 - clamp(elapsed / DECAY_SLOW, 0.0, 1.0);
    float a = (1.0 - smoothstep(-1.0, 1.0, d)) * fade * OPACITY;
    fragColor = vec4(mix(base.rgb, iCurrentCursorColor.rgb, a), base.a);
}
