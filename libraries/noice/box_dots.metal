#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct _12
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    int3 _m3;
};

struct box_dots_out
{
    float4 m_147 [[color(0)]];
};

struct box_dots_in
{
    float4 m_136 [[user(locn0)]];
    float4 m_138 [[user(locn1)]];
    int3 m_141 [[user(locn2)]];
};

static inline __attribute__((always_inline))
float2 _63(int _122)
{
    return float2(int2(_122 & 65535, int(uint(_122) >> uint(16)))) / float2(65536.0);
}

static inline __attribute__((always_inline))
float4 _8(thread const _12& _16, texture2d<float> v_6, sampler v_6Smplr, texture2d<float> v_7, sampler v_7Smplr)
{
    if (_16._m3.x == 0)
    {
        return _16._m2 * v_6.sample(v_6Smplr, _16._m1.xy, level(0.0));
    }
    int _45 = _16._m3.x & 7;
    int _49 = int(uint(_16._m3.x) >> uint(3));
    if (_45 == 1)
    {
        return _16._m2;
    }
    float2 _58 = _16._m1.xy;
    if (_45 == 2)
    {
        _58 = _63(_16._m3.y) + fast::min(fast::min(_58, _16._m1.zw - _58), float2(as_type<float>(_16._m3.z)));
    }
    float4 _84 = float4(0.0);
    if (_45 == 3)
    {
        _84 = v_7.sample(v_7Smplr, _58, level(0.0));
    }
    else
    {
        _84 = v_6.sample(v_6Smplr, _58, level(0.0));
    }
    if (_49 == 2)
    {
        _84.w = 1.0;
    }
    else
    {
        if (_49 == 1)
        {
            float3 _113 = _84.xyz / float3(fast::max(_84.w, 0.001000000047497451305389404296875));
            _84 = float4(_113.x, _113.y, _113.z, _84.w);
        }
    }
    return _16._m2 * _84;
}

fragment box_dots_out box_dots(box_dots_in in [[stage_in]], texture2d<float> v_6 [[texture(0)]], texture2d<float> v_7 [[texture(1)]], sampler v_6Smplr [[sampler(0)]], sampler v_7Smplr [[sampler(1)]])
{
    box_dots_out out = {};
    _12 _143 = _12{ float4(0.0), in.m_136, in.m_138, in.m_141 };
    out.m_147 = _8(_143, v_6, v_6Smplr, v_7, v_7Smplr);
    return out;
}

