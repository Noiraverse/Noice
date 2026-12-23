// A picture on each side of a cube that turns.
// picture: cat.png
// mesh: cube
Dot vs(Corner c)
{
  float s = sin(time * 0.6), k = cos(time * 0.6);
  float3x3 turn = { k, 0, s, 0, 1, 0, -s, 0, k };
  c.place = mul(turn, c.place);
  c.normal = mul(turn, c.normal);
  return seen(c);
}

float4 ps(Dot p) : SV_Target
{
  float4 cat = pictures[0].Sample(smooth, p.at);
  float3 color = lerp(float3(0.2, 0.22, 0.3), cat.rgb, cat.a);
  float light = 0.45 + 0.55 * saturate(dot(normalize(p.normal), normalize(float3(0.4, 0.8, 0.6))));
  return float4(color * light, 1);
}
