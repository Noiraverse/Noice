// Several meshes in one space. `which` is the number of the mesh, from 0 in the order of these lines.
// picture: bricks.png
// mesh: floor.obj 0 -1 0
// mesh: tree.obj -1.6 -1 -1 1.1
// mesh: tree.obj 1.9 -1 -1.6 0.8 40
// mesh: ball 0.9 -0.4 0.6 0.6
// mesh: ring -0.7 -0.8 1.3 0.5
Dot vs(Corner c)
{
  // The tops of the trees move in the wind.
  if (which == 1 || which == 2)
    c.place.x += 0.04 * c.place.y * c.place.y * sin(time * 1.5 + which);
  return seen(c);
}

float4 ps(Dot p) : SV_Target
{
  float3 color = pictures[0].Sample(smooth, p.at).rgb;
  if (which == 1 || which == 2)
    color = p.at.x < 0.5 ? float3(0.4, 0.26, 0.15) : float3(0.2, 0.55, 0.25);
  if (which == 3)
    color = float3(0.95, 0.75, 0.3);
  if (which == 4)
    color = float3(0.35, 0.6, 0.95);
  float3 normal = normalize(p.normal);
  float3 lamp = normalize(float3(0.6, 1, 0.5));
  float light = 0.35 + 0.65 * saturate(dot(normal, lamp));
  float shine = which > 2 ? pow(saturate(dot(normal, normalize(lamp + normalize(eye - p.place)))), 50) : 0;
  float3 night = float3(11, 10, 20) / 255;
  return float4(lerp(color * light + shine * 0.6, night, saturate((length(p.place) - 2.5) / 3)), 1);
}
