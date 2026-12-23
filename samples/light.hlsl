// A mesh with a lamp above it and a shine that follows the camera.
Dot vs(Corner c)
{
  return seen(c.place, c.normal);
}

float4 ps(Dot p) : SV_Target
{
  float3 normal = normalize(p.normal);
  float3 lamp = normalize(float3(0.6, 1, 0.4));
  float3 back = normalize(eye - p.place);
  float light = saturate(dot(normal, lamp));
  float shine = pow(saturate(dot(normal, normalize(lamp + back))), 60);
  float3 color = float3(0.95, 0.55, 0.25);
  return float4(color * (0.2 + 0.8 * light) + shine * 0.6, 1);
}
