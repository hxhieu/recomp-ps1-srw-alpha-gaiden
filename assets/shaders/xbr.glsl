/*
 * Full-screen adaptation of Hyllian's xBR for PSXRecomp.
 * Copyright (C) 2011-2016 Hyllian - sergiogdb@gmail.com
 *
 * Permission is hereby granted, free of charge, to any person obtaining a copy
 * of this software and associated documentation files (the "Software"), to deal
 * in the Software without restriction, including without limitation the rights
 * to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
 * copies of the Software, and to permit persons to whom the Software is
 * furnished to do so, subject to the following conditions:
 *
 * The above copyright notice and this permission notice shall be included in
 * all copies or substantial portions of the Software.
 *
 * THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
 * IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
 * AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
 * LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
 * OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
 * THE SOFTWARE.
 */

// The post-effect input has already been scaled to the game rectangle.
// Fetch the middle of each original PS1 pixel, including at fractional zoom.
vec3 sampleCell(vec2 cell) {
    vec2 pixel = (cell + 0.5) * (u_size / u_grid);
    return texelFetch(u_frame, ivec2(clamp(pixel, vec2(0.0), u_size - 1.0)), 0).rgb;
}

float colorDistance(vec3 a, vec3 b) {
    vec3 d = a - b;
    float y = dot(d, vec3(0.299, 0.587, 0.114));
    float u = dot(d, vec3(-0.169, -0.331, 0.500));
    float v = dot(d, vec3(0.500, -0.419, -0.081));
    return dot(abs(vec3(y, u, v)), vec3(48.0, 7.0, 6.0));
}

void main() {
    vec2 pixel = gl_FragCoord.xy - vec2(u_org);
    o = texelFetch(u_frame, ivec2(pixel), 0);
    vec2 stepSize = u_grid * u_rcp;
    if (any(greaterThan(stepSize, vec2(0.5)))) return;

    // Reflect the neighbourhood toward the nearest corner. Only pixels
    // intersecting the diagonal cut can change, so skip the interior.
    vec2 pos = pixel * stepSize;
    vec2 offset = fract(pos) - 0.5;
    float cut = abs(offset.x) + abs(offset.y) - 0.5;
    float coverage = clamp(0.5 + cut / length(stepSize), 0.0, 1.0);
    if (coverage == 0.0) return;

    vec2 p = floor(pos);
    vec2 x = vec2(offset.x < 0.0 ? -1.0 : 1.0, 0.0);
    vec2 y = vec2(0.0, offset.y < 0.0 ? -1.0 : 1.0);
    vec3 e = sampleCell(p);
    vec3 f = sampleCell(p + x);
    vec3 h = sampleCell(p + y);
    // Keep straight edges and any detail rendered inside a native pixel.
    if (e == f || e == h || e != o.rgb) return;

    // xBR measures continuity along the two candidate diagonals.
    //       B C
    //     D E F F4
    //     G H I I4
    //       H5 I5
    vec3 i = sampleCell(p + x + y);
    float across = 4.0 * colorDistance(f, h)
                 + colorDistance(e, sampleCell(p + x - y))
                 + colorDistance(e, sampleCell(p - x + y))
                 + colorDistance(i, sampleCell(p + 2.0 * x))
                 + colorDistance(i, sampleCell(p + 2.0 * y));
    float along = 4.0 * colorDistance(e, i)
                + colorDistance(f, sampleCell(p - y))
                + colorDistance(h, sampleCell(p - x))
                + colorDistance(f, sampleCell(p + 2.0 * x + y))
                + colorDistance(h, sampleCell(p + x + 2.0 * y));
    if (across < along) {
        vec3 side = colorDistance(e, f) <= colorDistance(e, h) ? f : h;
        o.rgb = mix(e, side, coverage);
    }
}
