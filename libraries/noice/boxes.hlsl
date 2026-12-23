// Boxes of a Ui, and pictures with draw_picture, over what shaders drew.
cbuffer Boxes : register(VALUES)
{
  // From the size that the program draws in to that of the window, from -1 to 1: how much larger, then the place of 0, 0.
  float4 area;
  // Left, top, width and height of each, and its color.
  float4 boxes[200];
  uint4 colors[50];
  // The part of the picture that is on each: left, top, right and bottom, from 0 to 1.
  float4 parts[200];
};

Texture2D picture0 : register(t0, space2);
SamplerState smooth : register(s0, space2);

struct Dot
{
  float4 position : SV_Position;
  float2 at : TEXCOORD0;
  nointerpolation float4 color : TEXCOORD1;
};

Dot vs(uint i : SV_VertexID, uint n : SV_InstanceID)
{
  Dot d;
  float2 way = float2(i == 1 || i == 3 || i == 4, i == 2 || i == 4 || i == 5);
  d.at = lerp(parts[n].xy, parts[n].zw, way);
  d.position = float4((boxes[n].xy + way * boxes[n].zw) * area.xy + area.zw, 0, 1);
  uint color = colors[n / 4][n % 4];
  // The first byte says how much of it is missing.
  d.color = float4((color >> uint3(16, 8, 0) & 255) / 255.0, 1 - (color >> 24) / 255.0);
  return d;
}

float4 ps(Dot d) : SV_Target
{
  // The dot itself, because pixel pictures shouldn't get soft.
  float2 size;
  picture0.GetDimensions(size.x, size.y);
  return d.color * picture0.Load(int3(min(d.at * size, size - 1), 0));
}
