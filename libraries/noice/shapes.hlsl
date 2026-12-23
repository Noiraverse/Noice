// The triangles of a Ui, over what shaders drew.
cbuffer Shapes : register(VALUES)
{
  // The same as in boxes.hlsl.
  float4 area;
  // Where each corner is, and its place on the picture.
  float4 corners[204];
  // Red, green, blue and alpha, with a byte each.
  uint4 colors[51];
};

Texture2D picture0 : register(t0, space2);
SamplerState smooth : register(s0, space2);

struct Dot
{
  float4 position : SV_Position;
  float2 at : TEXCOORD0;
  float4 color : TEXCOORD1;
};

Dot vs(uint i : SV_VertexID)
{
  Dot d;
  d.at = corners[i].zw;
  d.position = float4(corners[i].xy * area.xy + area.zw, 0, 1);
  d.color = (colors[i / 4][i % 4] >> uint4(0, 8, 16, 24) & 255) / 255.0;
  return d;
}

float4 ps(Dot d) : SV_Target
{
  float2 size;
  picture0.GetDimensions(size.x, size.y);
  return d.color * picture0.Load(int3(clamp(d.at * size, 0, size - 1), 0));
}
