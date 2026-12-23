// A tunnel with sliders. Each name of a slider or a button is a number in the shader.
// slider: speed 0.6 0 3
// slider: twist 1 -4 4
// slider: tiles 8 2 24
// slider: glow 0.6 0 2
// button: checks 1
float4 ps(Dot p) : SV_Target
{
  float2 at = (p.position.xy - size / 2) / size.y;
  float far = length(at) + 0.0001;
  float deep = 0.4 / far + time * speed;
  float around = atan2(at.y, at.x) / 6.2831853 + twist * 0.1 * 0.4 / far;
  float2 tile = float2(around * round(tiles), deep * 2);
  float3 color = 0.5 + 0.5 * cos(deep * 0.7 + float3(0, 2, 4));
  // A button is 0 or 1.
  float dark = fmod(abs(floor(tile.x) + floor(tile.y)), 2);
  float seam = smoothstep(0.02, 0.08, min(frac(tile.x), frac(tile.y)));
  color *= checks > 0.5 ? 0.45 + 0.55 * dark : 0.3 + 0.7 * seam;
  return float4(color * saturate(far * 3) + glow * exp(-far * 9) * float3(1, 0.85, 0.6), 1);
}
