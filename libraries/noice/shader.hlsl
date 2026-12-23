// What every shader can use. Noice puts this in front of it. VALUES is where the values are, which differs between vs and ps.
cbuffer Values : register(VALUES)
{
  row_major float4x4 camera;
  row_major float4x4 spot;
  float3 eye;
  float time;
  float2 size;
  float2 mouse;
  float down;
  int which;
};

// Only for ps: pictures[0].Sample(smooth, p.at)
Texture2D pictures[4] : register(t0, space2);
SamplerState smooth : register(s0, space2);

struct Corner
{
  float3 place : TEXCOORD0;
  float3 normal : TEXCOORD1;
  float2 at : TEXCOORD2;
};

struct Dot
{
  float4 position : SV_Position;
  float3 place : TEXCOORD0;
  float3 normal : TEXCOORD1;
  float2 at : TEXCOORD2;
};

// A corner as the camera sees it, with its mesh at its spot.
Dot seen(Corner c)
{
  Dot d;
  float4 place = mul(spot, float4(c.place, 1));
  d.position = mul(camera, place);
  d.place = place.xyz;
  d.normal = mul((float3x3)spot, c.normal);
  d.at = c.at;
  return d;
}

// One triangle that covers the whole window, for shaders without a vs.
Dot noice_window(uint i : SV_VertexID)
{
  Dot d;
  d.at = float2(i == 1 ? 2 : 0, i == 2 ? 2 : 0);
  d.position = float4(d.at.x * 2 - 1, 1 - d.at.y * 2, 0, 1);
  d.place = 0;
  d.normal = 0;
  return d;
}
#line 1
