#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct _10
{
    float4 _m0;
    float3 _m1;
    float4 _m2;
};

struct light_dots_out
{
    float4 m_53 [[color(0)]];
};

struct light_dots_in
{
    float3 m_44 [[user(locn0)]];
    float4 m_47 [[user(locn1)]];
};

static inline __attribute__((always_inline))
float4 _7(thread const _10& _14, texture2d<float> v_6, sampler v_6Smplr)
{
    if (_14._m1.z > 0.5)
    {
        return _14._m2;
    }
    return _14._m2 * v_6.sample(v_6Smplr, _14._m1.xy, level(0.0));
}

fragment light_dots_out light_dots(light_dots_in in [[stage_in]], texture2d<float> v_6 [[texture(0)]], sampler v_6Smplr [[sampler(0)]])
{
    light_dots_out out = {};
    _10 _49 = _10{ float4(0.0), in.m_44, in.m_47 };
    out.m_53 = _7(_49, v_6, v_6Smplr);
    return out;
}

