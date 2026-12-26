// What HLSL has and Metal's language has not, or in another way. It is white where all of it is right. shader_test.na draws it on Macs.
#define half_way(a, b) lerp(a, b, 0.5)
#define three(a) float3(1, a)
static const float pi = 3.14159265;
static const int count = 3;
static const float3 tints[count] = { float3(1, 0, 0), {0, 1, 0}, float3(0, 0, 1), };

struct Hit
{
  float far : TEXCOORD0;
  nointerpolation int kernel;
};

float later(float x);

// A function with a name that HLSL has too.
float3 reflect(float3 a) { return -a; }

void both(float a, out float s, inout float3 c)
{
  sincos(a, s, c.x);
  c.yz += 1;
}

float later(float x)
{
  return x % 2;
}

float is_near(float a, float b)
{
  return abs(a - b) < 0.001 ? 1 : 0;
}

float4 ps(Dot p) : SV_Target
{
  float good = 1;
  Hit hit = (Hit)0;
  hit.kernel = 2;
  good *= hit.far == 0;
  float3 c = 1.xxx;
  float s;
  both(pi / 2, s, c);
  good *= is_near(s, 1) * is_near(c.x, 0) * is_near(c.y, 2);
  float3 sum = 0;
  [unroll] for (int i = 0; i < count; i++)
    sum += tints[i] * (i % 2 == 0 ? 1.0f : 0.5h);
  good *= is_near(sum.y, 0.5) * is_near(sum.z, 1);
  good *= is_near(later(5.5), 1.5) * is_near(half_way(2, 4), 3) * is_near(reflect(sum).x, -1);
  // The rows and columns of a matrix.
  float2x2 turn = { 0, 1, 2, 3 };
  float2 turned = mul(turn, float2(1, 10));
  good *= is_near(turned.x, 10) * is_near(turned.y, 32) * is_near(mul(float2(1, 10), turn).x, 20) * is_near(turn[1].x, 2);
  float2x3 wide = float2x3(1, 2, 3, 4, 5, 6);
  good *= is_near(mul(wide, float3(1, 0, 1)).y, 10) * is_near(transpose(wide)[2].y, 6);
  // Longer vectors lose their end, and a number fills one.
  float2 less = (float2)sum;
  float3 more = pow(float3(2, 3, 4), 2);
  good *= is_near(less.y, 0.5) * is_near(more.y, 9) * is_near(max(sum, 0.75).y, 0.75);
  good *= is_near(dot(float4(1, 2, 3, 4), 1), 10) * is_near(asfloat(asuint(1.5)), 1.5) * is_near(round(2.5), 2);
  // The parts of a vector can be of other kinds.
  int3 mixed = int3(float2(1.5, 2.5), 3u);
  good *= mixed.x == 1 && mixed.y == 2 && mixed.z == 3 && all(bool3(bool2(1, 2), 1.0)) && is_near(three(sum.yz).y, 0.5);
  // Both sides of a choice can differ, and each part can choose for itself.
  float3 chosen = sum.y > 2 ? sum : 0;
  float3 each = sum > 0.75 ? float3(5, 6, 7) : 1;
  good *= is_near(chosen.x, 0) * is_near(each.x, 5) * is_near(each.y, 1);
  uint bits = 0x1F;
  bits >>= 1;
  bits ^= 1u;
  good *= bits == 14;
  do { s -= 0.5; } while (s > 0);
  switch (hit.kernel)
  {
    case 1: s = 1; break;
    default: s = 2;
  }
  good *= s == 2 && all(tints[0].yz == 0) && !any(sum < 0);
  if (good < 0.5)
    discard;
  clip(good - 0.5);
  return good;
}
