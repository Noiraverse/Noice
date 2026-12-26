// What stands before a program's own shader on a Mac. hlsl.na turns the shader into Metal's language and puts it where USER is.
// What HLSL has and Metal lacks, or does in another way, begins with h_ here.
#include <metal_stdlib>
using namespace metal;
// So that a mistake in here doesn't look like one of the program.
#line 200001

// How many parts a type has, or 0 for a matrix or a struct, and what each part is.
template<typename T> struct h_kind { enum { n = 0, rank = 0 }; };
#define H_KIND(T, r) \
  template<> struct h_kind<T> { enum { n = 1, rank = r }; }; \
  template<> struct h_kind<T##2> { enum { n = 2, rank = r }; }; \
  template<> struct h_kind<T##3> { enum { n = 3, rank = r }; }; \
  template<> struct h_kind<T##4> { enum { n = 4, rank = r }; };
H_KIND(bool, 1)
H_KIND(int, 1)
H_KIND(uint, 2)
H_KIND(float, 3)
#undef H_KIND

template<int r> struct h_part { typedef int type; };
template<> struct h_part<2> { typedef uint type; };
template<> struct h_part<3> { typedef float type; };
template<typename P, int n> struct h_vec { typedef vec<P, n> type; };
template<typename P> struct h_vec<P, 1> { typedef P type; };

// Another type for a value, as HLSL does it: a number fills a vector, and a vector that is too long loses its end.
template<typename T, typename F, int a = h_kind<T>::n, int b = h_kind<F>::n> struct h_turn { static T to(F x) { return T(x); } };
template<typename T, typename F> struct h_turn<T, F, 1, 2> { static T to(F x) { return T(x.x); } };
template<typename T, typename F> struct h_turn<T, F, 1, 3> { static T to(F x) { return T(x.x); } };
template<typename T, typename F> struct h_turn<T, F, 1, 4> { static T to(F x) { return T(x.x); } };
template<typename T, typename F> struct h_turn<T, F, 2, 3> { static T to(F x) { return T(x.xy); } };
template<typename T, typename F> struct h_turn<T, F, 2, 4> { static T to(F x) { return T(x.xy); } };
template<typename T, typename F> struct h_turn<T, F, 3, 4> { static T to(F x) { return T(x.xyz); } };
template<typename T, typename F> struct h_turn<T, F, 0, 1> { static T to(F) { return T{}; } };
template<> struct h_turn<float3x3, float4x4, 0, 0> { static float3x3 to(float4x4 m) { return float3x3(m[0].xyz, m[1].xyz, m[2].xyz); } };
template<> struct h_turn<float2x2, float4x4, 0, 0> { static float2x2 to(float4x4 m) { return float2x2(m[0].xy, m[1].xy); } };
template<> struct h_turn<float2x2, float3x3, 0, 0> { static float2x2 to(float3x3 m) { return float2x2(m[0].xy, m[1].xy); } };
template<typename T, typename F> T h_to(F x) { return h_turn<T, F>::to(x); }

// A vector from parts of other kinds, such as int3(float2, int), which Metal doesn't take.
template<typename T> struct h_item { typedef T type; };
template<typename P, int n> struct h_item<vec<P, n>> { typedef P type; };
template<typename T, typename... A> T h_make(A... a) { return T(h_to<typename h_vec<typename h_item<T>::type, h_kind<A>::n>::type>(a)...); }

// The type that two or three values have together.
template<typename A, typename B> struct h_both
{
  enum { a = (int)h_kind<A>::n, b = (int)h_kind<B>::n, n = a == 1 ? b : b == 1 ? a : a < b ? a : b };
  enum { rank = (int)h_kind<A>::rank > (int)h_kind<B>::rank ? (int)h_kind<A>::rank : (int)h_kind<B>::rank };
  typedef typename h_vec<typename h_part<rank>::type, n>::type type;
  typedef typename h_vec<float, n>::type real;
};
template<typename A, typename B, typename C> struct h_three
{
  typedef typename h_both<typename h_both<A, B>::type, C>::type type;
  typedef typename h_both<typename h_both<A, B>::type, C>::real real;
};

#define H_ONE(name, what) template<typename A> auto h_##name(A one) { typedef typename h_both<A, A>::real T; T a = h_to<T>(one); return what; }
#define H_TWO(name, kind, what) template<typename A, typename B> auto h_##name(A one, B two) { typedef typename h_both<A, B>::kind T; T a = h_to<T>(one); T b = h_to<T>(two); return what; }
#define H_THREE(name, kind, what) template<typename A, typename B, typename C> auto h_##name(A one, B two, C three) { typedef typename h_three<A, B, C>::kind T; T a = h_to<T>(one); T b = h_to<T>(two); T c = h_to<T>(three); return what; }

static float h_sum(float a, float b) { return a * b; }
static float h_sum(float2 a, float2 b) { return dot(a, b); }
static float h_sum(float3 a, float3 b) { return dot(a, b); }
static float h_sum(float4 a, float4 b) { return dot(a, b); }

H_ONE(sin, sin(a))
H_ONE(cos, cos(a))
H_ONE(tan, tan(a))
H_ONE(asin, asin(a))
H_ONE(acos, acos(a))
H_ONE(atan, atan(a))
H_ONE(sinh, sinh(a))
H_ONE(cosh, cosh(a))
H_ONE(tanh, tanh(a))
H_ONE(exp, exp(a))
H_ONE(exp2, exp2(a))
H_ONE(log, log(a))
H_ONE(log2, log2(a))
H_ONE(log10, log10(a))
H_ONE(sqrt, sqrt(a))
H_ONE(rsqrt, rsqrt(a))
H_ONE(rcp, 1.0f / a)
H_ONE(floor, floor(a))
H_ONE(ceil, ceil(a))
H_ONE(round, rint(a))
H_ONE(trunc, trunc(a))
H_ONE(frac, a - floor(a))
H_ONE(saturate, saturate(a))
H_ONE(sign, sign(a))
H_ONE(radians, a * 0.017453292519943295f)
H_ONE(degrees, a * 57.29577951308232f)
H_ONE(normalize, normalize(a))
H_ONE(length, sqrt(h_sum(a, a)))
H_ONE(ddx, dfdx(a))
H_ONE(ddy, dfdy(a))
H_ONE(ddx_fine, dfdx(a))
H_ONE(ddy_fine, dfdy(a))
H_ONE(ddx_coarse, dfdx(a))
H_ONE(ddy_coarse, dfdy(a))
H_ONE(fwidth, fwidth(a))
H_ONE(isnan, isnan(a))
H_ONE(isinf, isinf(a))
H_ONE(isfinite, isfinite(a))
H_TWO(pow, real, pow(a, b))
H_TWO(fmod, real, fmod(a, b))
H_TWO(atan2, real, atan2(a, b))
H_TWO(step, real, step(a, b))
H_TWO(dot, real, h_sum(a, b))
H_TWO(distance, real, sqrt(h_sum(a - b, a - b)))
H_TWO(cross, real, cross(a, b))
H_TWO(reflect, real, reflect(a, b))
H_TWO(min, type, min(a, b))
H_TWO(max, type, max(a, b))
H_THREE(lerp, real, a + (b - a) * c)
H_THREE(smoothstep, real, smoothstep(a, b, c))
H_THREE(clamp, type, min(max(a, b), c))
H_THREE(mad, type, a * b + c)

template<typename A, typename B> auto h_refract(A one, B two, float much) { typedef typename h_both<A, B>::real T; return refract(h_to<T>(one), h_to<T>(two), much); }
template<typename A> auto h_abs(A one) { typedef typename h_both<A, A>::type T; T a = h_to<T>(one); return max(a, -a); }
static bool h_any(bool a) { return a; }
static bool h_any(int a) { return a != 0; }
static bool h_any(uint a) { return a != 0; }
static bool h_any(float a) { return a != 0; }
#define H_SOME(P, n) \
  static bool h_any(P##n a) { return any(a != P##n(0)); } \
  static bool h_all(P##n a) { return all(a != P##n(0)); }
H_SOME(int, 2)
H_SOME(int, 3)
H_SOME(int, 4)
H_SOME(uint, 2)
H_SOME(uint, 3)
H_SOME(uint, 4)
H_SOME(float, 2)
H_SOME(float, 3)
H_SOME(float, 4)
#undef H_SOME
static bool h_any(bool2 a) { return any(a); }
static bool h_any(bool3 a) { return any(a); }
static bool h_any(bool4 a) { return any(a); }
static bool h_all(bool2 a) { return all(a); }
static bool h_all(bool3 a) { return all(a); }
static bool h_all(bool4 a) { return all(a); }
static bool h_all(bool a) { return a; }
static bool h_all(int a) { return a != 0; }
static bool h_all(uint a) { return a != 0; }
static bool h_all(float a) { return a != 0; }
template<typename A> void h_clip(A a) { if (h_any(a < A(0))) discard_fragment(); }

template<typename A> auto h_asfloat(A a) { return as_type<typename h_vec<float, h_kind<A>::n>::type>(a); }
template<typename A> auto h_asint(A a) { return as_type<typename h_vec<int, h_kind<A>::n>::type>(a); }
template<typename A> auto h_asuint(A a) { return as_type<typename h_vec<uint, h_kind<A>::n>::type>(a); }
template<typename A> A h_countbits(A a) { return popcount(a); }
template<typename A> A h_reversebits(A a) { return reverse_bits(a); }

// The rest of a division, which HLSL also has for numbers with a point.
template<typename T, int rank> struct h_rest { static T of(T a, T b) { return a % b; } };
template<typename T> struct h_rest<T, 3> { static T of(T a, T b) { return fmod(a, b); } };
template<typename A, typename B> auto h_mod(A a, B b) { typedef typename h_both<A, B>::type T; return h_rest<T, h_kind<T>::rank>::of(h_to<T>(a), h_to<T>(b)); }

// yes ? a : b
template<typename T> T h_pick(bool yes, T a, T b) { return yes ? a : b; }
template<typename A, typename B> auto h_pick(bool yes, A a, B b) { typedef typename h_both<A, B>::type T; return yes ? h_to<T>(a) : h_to<T>(b); }
template<int n, typename A, typename B> auto h_pick(vec<bool, n> yes, A a, B b) { typedef typename h_both<A, B>::type P; typedef typename h_vec<typename h_part<h_kind<P>::rank>::type, n>::type T; return select(h_to<T>(b), h_to<T>(a), yes); }

// Metal says columns where HLSL says rows, for all matrices, so these are the other way round.
#define H_MUL(r, c) \
  static float##r h_mul(float##r##x##c m, float##c v) { return v * m; } \
  static float##c h_mul(float##r v, float##r##x##c m) { return m * v; } \
  static float##r##x##2 h_mul(float##r##x##c a, float##c##x##2 b) { return b * a; } \
  static float##r##x##3 h_mul(float##r##x##c a, float##c##x##3 b) { return b * a; } \
  static float##r##x##4 h_mul(float##r##x##c a, float##c##x##4 b) { return b * a; } \
  static float##r##x##c h_mul(float##r##x##c m, float v) { return m * v; } \
  static float##r##x##c h_mul(float v, float##r##x##c m) { return m * v; } \
  static float##c##x##r h_transpose(float##r##x##c m) { return transpose(m); }
H_MUL(2, 2)
H_MUL(2, 3)
H_MUL(2, 4)
H_MUL(3, 2)
H_MUL(3, 3)
H_MUL(3, 4)
H_MUL(4, 2)
H_MUL(4, 3)
H_MUL(4, 4)
#undef H_MUL
template<typename M> float h_determinant(M m) { return determinant(m); }

typedef sampler SamplerState;

struct Texture2D
{
  texture2d<float> t;

  template<typename P> float4 Sample(sampler s, P at) const { return t.sample(s, h_to<float2>(at)); }
  template<typename P, typename L> float4 SampleLevel(sampler s, P at, L l) const { return t.sample(s, h_to<float2>(at), level(float(l))); }
  template<typename P, typename L> float4 SampleBias(sampler s, P at, L l) const { return t.sample(s, h_to<float2>(at), bias(float(l))); }
  template<typename P> float4 SampleGrad(sampler s, P at, float2 x, float2 y) const { return t.sample(s, h_to<float2>(at), gradient2d(x, y)); }
  // Nothing is outside of the picture, and that is 0.
  template<typename P> float4 Load(P where) const
  {
    int3 at = h_to<int3>(where);
    if (at.z < 0 || at.z >= int(t.get_num_mip_levels()) || at.x < 0 || at.y < 0 || at.x >= int(t.get_width(at.z)) || at.y >= int(t.get_height(at.z)))
      return float4(0);
    return t.read(uint2(at.xy), uint(at.z));
  }
  template<typename W, typename H> void GetDimensions(thread W& w, thread H& h) const { w = W(t.get_width()); h = H(t.get_height()); }
  template<typename W, typename H, typename L> void GetDimensions(uint l, thread W& w, thread H& h, thread L& levels) const { w = W(t.get_width(l)); h = H(t.get_height(l)); levels = L(t.get_num_mip_levels()); }
};

struct ByteAddressBuffer
{
  const device uint* p;

  uint Load(uint at) const { return p[at / 4]; }
  uint2 Load2(uint at) const { at /= 4; return uint2(p[at], p[at + 1]); }
  uint3 Load3(uint at) const { at /= 4; return uint3(p[at], p[at + 1], p[at + 2]); }
  uint4 Load4(uint at) const { at /= 4; return uint4(p[at], p[at + 1], p[at + 2], p[at + 3]); }
};

// The same as in shader.hlsl.
struct Values
{
  float4x4 camera;
  float4x4 spot;
  packed_float3 eye;
  float time;
  float2 size;
  float2 mouse;
  float down;
  int which;
  int copied;
  int nothing;
  packed_float3 paint;
  float nothing_too;
  float4 numbers[2];
};

struct Corner
{
  float3 place;
  float3 normal;
  float2 at;
  uint copy;
};

struct Dot
{
  float4 position;
  float3 place;
  float3 normal;
  float2 at;
  float3 color;
  uint copy;
};

// A function of a program sees the values and the pictures without getting them, so all of them are inside of one struct.
struct Program
{
  float4x4 camera;
  float4x4 spot;
  float3 eye;
  float time;
  float2 size;
  float2 mouse;
  float down;
  int which;
  int copied;
  float3 paint;
  float4 numbers[2];
  ByteAddressBuffer copies;
  Texture2D picture0;
  Texture2D picture1;
  Texture2D picture2;
  Texture2D picture3;
  sampler smooth;

  // Before the variables of the shader, because they can begin with these.
  Program(constant Values& v) : camera(v.camera), spot(v.spot), eye(v.eye), time(v.time), size(v.size), mouse(v.mouse), down(v.down), which(v.which), copied(v.copied), paint(v.paint), numbers{v.numbers[0], v.numbers[1]} {}

  Dot seen(Corner c)
  {
    Dot d;
    float3 place = (float4(c.place, 1) * spot).xyz;
    d.normal = c.normal * h_to<float3x3>(spot);
    d.color = paint;
    if (copied != 0)
    {
      float4 to = as_type<float4>(copies.Load4(c.copy * 24));
      uint2 more = copies.Load2(c.copy * 24 + 16);
      float angle = as_type<float>(more.x);
      float2 way = float2(cos(angle), sin(angle)) * to.w;
      place = to.xyz + float3(way.x * c.place.x + way.y * c.place.z, to.w * c.place.y, way.x * c.place.z - way.y * c.place.x);
      d.normal = float3(way.x * c.normal.x + way.y * c.normal.z, to.w * c.normal.y, way.x * c.normal.z - way.y * c.normal.x);
      d.color = float3(uint3(more.y >> 16, more.y >> 8, more.y) & 255) / 255.0;
    }
    d.position = float4(place, 1) * camera;
    d.place = place;
    d.at = c.at;
    d.copy = c.copy;
    return d;
  }

  Dot noice_window(uint i)
  {
    Dot d;
    d.at = float2(i == 1 ? 2 : 0, i == 2 ? 2 : 0);
    d.position = float4(d.at.x * 2 - 1, 1 - d.at.y * 2, 0, 1);
    d.place = float3(0);
    d.normal = float3(0);
    d.color = paint;
    d.copy = 0;
    return d;
  }

#line 1
USER
#line 100001
};

struct CornerIn
{
  float3 place [[attribute(0)]];
  float3 normal [[attribute(1)]];
  float2 at [[attribute(2)]];
};

struct DotOut
{
  float4 position [[position]];
  float3 place [[user(locn0)]];
  float3 normal [[user(locn1)]];
  float2 at [[user(locn2)]];
  float3 color [[user(locn3)]];
  uint copy [[user(locn4), flat]];
};

static DotOut h_out(Dot d)
{
  DotOut o;
  o.position = d.position;
  o.place = d.place;
  o.normal = d.normal;
  o.at = d.at;
  o.color = d.color;
  o.copy = d.copy;
  return o;
}

static float4 h_color(float4 c) { return c; }
static float4 h_color(float3 c) { return float4(c, 1); }

#if defined(H_WINDOW)
vertex DotOut noice_window(uint i [[vertex_id]], constant Values& v [[buffer(1)]])
{
  Program p(v);
  return h_out(p.noice_window(i));
}
#elif defined(H_CORNERS)
vertex DotOut vs(CornerIn in [[stage_in]], uint copy [[instance_id]], const device uint* copies [[buffer(0)]], constant Values& v [[buffer(1)]])
{
  Program p(v);
  p.copies.p = copies;
  Corner c;
  c.place = in.place;
  c.normal = in.normal;
  c.at = in.at;
  c.copy = copy;
  return h_out(p.vs(c));
}
#else
fragment float4 ps(DotOut in [[stage_in]], constant Values& v [[buffer(0)]], texture2d<float> picture0 [[texture(0)]], texture2d<float> picture1 [[texture(1)]], texture2d<float> picture2 [[texture(2)]], texture2d<float> picture3 [[texture(3)]], sampler reader [[sampler(0)]])
{
  Program p(v);
  p.picture0.t = picture0;
  p.picture1.t = picture1;
  p.picture2.t = picture2;
  p.picture3.t = picture3;
  p.smooth = reader;
  Dot d;
  d.position = in.position;
  d.place = in.place;
  d.normal = in.normal;
  d.at = in.at;
  d.color = in.color;
  d.copy = in.copy;
  return h_color(p.ps(d));
}
#endif
