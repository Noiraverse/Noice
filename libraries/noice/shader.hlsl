// What every shader can use. Noice puts this in front of it. VALUES is where the values are, which differs between vs and ps.
cbuffer Values : register(VALUES)
{
  row_major float4x4 camera;
  float3 eye;
  float time;
  float2 size;
  float2 mouse;
  float down;
};

struct Corner
{
  float3 place : TEXCOORD0;
  float3 normal : TEXCOORD1;
};

struct Dot
{
  float4 position : SV_Position;
  float3 place : TEXCOORD0;
  float3 normal : TEXCOORD1;
};

// A corner as the camera sees it.
Dot seen(float3 place, float3 normal)
{
  Dot d;
  d.position = mul(camera, float4(place, 1));
  d.place = place;
  d.normal = normal;
  return d;
}

// One triangle that covers the whole window, for shaders without a vs.
Dot noice_window(uint i : SV_VertexID)
{
  Dot d;
  d.position = float4(i == 1 ? 3 : -1, i == 2 ? -3 : 1, 0, 1);
  d.place = 0;
  d.normal = 0;
  return d;
}
#line 1
