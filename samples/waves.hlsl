// Colored waves around the mouse, over the whole window.
float4 ps(Dot p) : SV_Target
{
  float2 at = (p.position.xy - size / 2) / size.y;
  float2 finger = (mouse - size / 2) / size.y;
  float far = length(at - finger);
  float wave = sin(far * 40 - time * 3) * exp(-far * 3);
  float slow = sin(at.x * 5 + time) + sin(at.y * 7 - time * 0.7);
  float3 color = 0.5 + 0.5 * cos(slow + wave * 2 + float3(0, 2, 4));
  return float4(color * (0.6 + 0.4 * wave), 1);
}
