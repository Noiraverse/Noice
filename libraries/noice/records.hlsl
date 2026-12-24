// The lists of a Ui, with one record for each box, letter, triangle, piece of a line or picture.
cbuffer Frame : register(VALUES)
{
  // From the size that the program draws in to that of the window, from -1 to 1: how much larger, then the place of 0, 0.
  float4 area;
  // The first record of this draw, where the records begin, and how the picture is read: 1 when its colors have their alpha in them,
  // and 2 when it has none.
  uint4 from;
};

// Four numbers at each place. A record has what it is and where its numbers begin, its color, and two more for a line.
ByteAddressBuffer lists : register(t0, space0);

Texture2D picture0 : register(t0, space2);
SamplerState smooth : register(s0, space2);

struct Dot
{
  float4 position : SV_Position;
  float2 at : TEXCOORD0;
  float4 color : TEXCOORD1;
  // 1 for what has no picture, and the second one is `from.z`.
  nointerpolation float2 how : TEXCOORD2;
};

float4 four(uint place)
{
  return asfloat(lists.Load4(place * 16));
}

Dot vs(uint i : SV_VertexID, uint n : SV_InstanceID)
{
  uint4 what = lists.Load4((from.y + from.x + n) * 16);
  uint kind = what.x >> 28;
  uint place = what.x & 0xfffffff;
  // The corners of its two triangles: left top, right top, left bottom, right bottom.
  uint corner = i < 3 ? i : i == 3 ? 2 : i == 4 ? 1 : 3;
  float2 way = float2(corner & 1, corner >> 1);
  // The first byte says how much of the color is missing.
  float4 color = float4((what.y >> uint3(16, 8, 0) & 255) / 255.0, 1 - (what.y >> 24) / 255.0);
  float2 spot;
  float2 at = way;
  Dot d;
  d.how = float2(kind == 0, from.z);
  if (kind == 1)
  {
    // A letter: left, top, right and bottom, and the same on its picture.
    float4 box = four(place);
    float4 part = four(place + 1);
    spot = float2(corner & 1 ? box.z : box.x, corner >> 1 ? box.w : box.y);
    at = float2(corner & 1 ? part.z : part.x, corner >> 1 ? part.w : part.y);
  }
  else if (kind == 2 || kind == 4)
  {
    // A triangle, with a color at each corner. The second half of the six is nothing.
    uint k = place + min(i, 2) * 2;
    float4 a = four(k);
    float4 b = four(k + 1);
    spot = a.xy;
    color = float4(a.zw, b.xy);
    at = b.zw;
    d.how.x = kind == 4;
  }
  else if (kind == 3)
  {
    // A piece of a line: four corners, and a row of dots in the picture that goes across it.
    float4 two = four(place + (corner >> 1));
    spot = corner & 1 ? two.zw : two.xy;
    float side = what.w & 0xffff;
    float x = (what.z >> 16) + 0.5;
    at = float2(corner >> 1 ? x + (what.w >> 16) : x, (what.z & 0xffff) + 0.5) / side;
  }
  else
  {
    // A box or a whole picture: left, top, width and height.
    float4 box = four(place);
    spot = float2(corner & 1 ? box.x + box.z : box.x, corner >> 1 ? box.y + box.w : box.y);
  }
  d.position = float4(spot * area.xy + area.zw, 0, 1);
  d.at = at;
  d.color = color;
  return d;
}

float4 ps(Dot d) : SV_Target
{
  float4 color = picture0.SampleLevel(smooth, d.at, 0);
  color.a = d.how.y > 1.5 ? 1 : color.a;
  color.rgb /= d.how.y == 1 ? max(color.a, 0.001) : 1;
  return d.how.x > 0.5 ? d.color : d.color * color;
}
