// The shaders of the test for passes, in shader_test.na: a shadow, light that is stronger than 1, and its way back to the screen.
// After a change, glslangValidator makes the .spv files again, here for `lit`:
//   glslangValidator -D -V --target-env vulkan1.1 -S frag -e lit -o lit.spv plates.hlsl
[[vk::binding(0, 0)]] cbuffer Values
{
  float4 lamp;
  float4 rest[1000];
  float4 last;
};
[[vk::binding(1, 0)]] Texture2DArray far;
[[vk::binding(2, 0)]] SamplerComparisonState shadow;

[[vk::binding(0, 0)]] Texture2D seen;
[[vk::binding(1, 0)]] SamplerState smooth_reader;

// A square of the size 1 in the middle, moved to where each copy is.
float4 square(float2 place : TEXCOORD0, float3 at : TEXCOORD1) : SV_Position
{
  return float4(place + at.xy, at.z, 1);
}

struct Whole
{
  float4 position : SV_Position;
  float2 at : TEXCOORD0;
};

// One triangle over all of the picture.
Whole whole(uint i : SV_VertexID)
{
  Whole w;
  w.at = float2((i << 1) & 2, i & 2);
  w.position = float4(w.at * float2(2, -2) + float2(-1, 1), 0.5, 1);
  return w;
}

// Dark where the plate for depth has something in front of 0.6.
float4 lit(Whole w) : SV_Target
{
  return lamp * far.SampleCmpLevelZero(shadow, float3(w.at, last.x), 0.6) + float4(0, 0, last.y, 1);
}

// Everything is four times as strong as the screen can show.
float4 shown(Whole w) : SV_Target
{
  return float4(seen.SampleLevel(smooth_reader, w.at, 0).rgb / 4, 1);
}
