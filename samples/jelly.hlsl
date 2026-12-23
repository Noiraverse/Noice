// A mesh that wobbles. vs moves the corners, and ps colors them by the way they look.
Dot vs(Corner c)
{
  float push = 0.12 * sin(c.place.y * 6 + time * 3) + 0.08 * sin(c.place.x * 8 - time * 2);
  return seen(c.place + c.normal * push, c.normal);
}

float4 ps(Dot p) : SV_Target
{
  // How the side looks after the wobble, from the dots next to this one.
  float3 normal = normalize(cross(ddy(p.place), ddx(p.place)));
  float3 back = normalize(eye - p.place);
  float edge = pow(1 - saturate(abs(dot(normal, back))), 2);
  float3 color = 0.5 + 0.5 * cos(normal * 2 + float3(0, 2, 4) + time * 0.3);
  return float4(color * (0.35 + 0.65 * abs(normal.y)) + edge * 0.5, 1);
}
