#pragma clang diagnostic ignored "-Wmissing-prototypes"

#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct _5
{
    int4 _m0[1];
};

struct _10
{
    float4 _m0;
    int4 _m1;
    float4 _m2;
};

struct _15
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    int3 _m3;
};

struct packed_corners_out
{
    float4 m_546 [[user(locn0)]];
    float4 m_548 [[user(locn1)]];
    int3 m_551 [[user(locn2)]];
    float4 gl_Position [[position]];
};

struct packed_corners_in
{
    int4 m_537 [[attribute(0)]];
    int4 m_539 [[attribute(1)]];
};

static inline __attribute__((always_inline))
float4 _93(float2 _469, constant _10& v_12)
{
    return float4((_469 * v_12._m0.xy) + v_12._m0.zw, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float3 _98(int _481)
{
    return float3((int3(_481) >> int3(16, 8, 0)) & int3(255)) / float3(255.0);
}

static inline __attribute__((always_inline))
float4 _280(int _493)
{
    return float4(_98(_493), 1.0 - (float(int(uint(_493) >> uint(24))) / 255.0));
}

static inline __attribute__((always_inline))
float2 _321(int _502)
{
    return float2(int2(_502 & 65535, int(uint(_502) >> uint(16)))) / float2(65536.0);
}

static inline __attribute__((always_inline))
float2 _401(int _511, const device _5& v_7)
{
    float2 _521 = as_type<float2>(v_7._m0[_511 + 1].xy) - as_type<float2>(v_7._m0[_511].zw);
    return float2(_521.y, -_521.x) / float2(fast::max(length(_521), 9.9999999747524270787835121154785e-07));
}

static inline __attribute__((always_inline))
_15 _22(int _28, int _29, int4 _30, int4 _33, bool _35, const device _5& v_7, constant _10& v_12)
{
    int4 _31 = _30;
    int4 _34 = _33;
    int _42 = int(uint(_31.x) >> uint(28));
    if (_42 >= 12)
    {
        if (_28 >= 4)
        {
            return _15{ float4(0.0), float4(0.0), float4(0.0), int3(0) };
        }
        int2 _58 = _31.zw;
        int _64 = _31.x & 4095;
        if (_28 == 1)
        {
            _58 = _34.xy;
            _64 = (_31.x >> 12) & 4095;
        }
        else
        {
            if (_28 > 1)
            {
                _58 = _34.zw;
                _64 = ((_31.x >> 24) & 15) + (int(uint(_31.y) >> uint(24)) * 16);
            }
        }
        return _15{ _93(as_type<float2>(_58), v_12), float4(0.0), float4(_98(_31.y), float(_64) / 4095.0), int3(1, 0, 0) };
    }
    if (_42 >= 8)
    {
        int _118 = _31.w;
        int _124 = (_118 >> ((_28 >> 2) * 8)) & 255;
        int _131 = _31.x;
        int _136 = v_12._m1.w + (((_131 & 2147483647) + _124) * 2);
        int _139 = _136 + 1;
        int _146 = _31.z;
        float2 _151 = as_type<float2>(int2(_34[_28 >> 2], _146)) + as_type<float2>(v_7._m0[_136].yz);
        int2 _152 = as_type<int2>(_151);
        _31 = int4(_31.x, _31.y, _152.x, _152.y);
        int2 _166 = as_type<int2>(_151 + select(float2(0.0), as_type<float2>(int2(v_7._m0[_136].w, v_7._m0[_139].x)), bool2(_124 != 0)));
        _34 = int4(_166.x, _166.y, _34.z, _34.w);
        _34 = int4(_34.x, _34.y, v_7._m0[_139].yz.x, v_7._m0[_139].yz.y);
        _31.x = 0;
        _42 = 1;
    }
    else
    {
        if ((_42 == 0) && (_31.x != 0))
        {
            float4 _188 = as_type<float4>(int4(_31.zw, _34.xy));
            int _190 = _28 >> 2;
            if (_190 < 2)
            {
                _188 = float4((_190 == 1) ? ((_188.x + _188.z) - 2.0) : _188.x, _188.y + 2.0, 2.0, _188.w - 4.0);
            }
            else
            {
                _188 = float4(_188.x + 2.0, (_190 == 3) ? ((_188.y + _188.w) - 2.0) : _188.y, _188.z - 4.0, 2.0);
            }
            if ((_188.z <= 0.0) || (_188.w <= 0.0))
            {
                return _15{ float4(0.0), float4(0.0), float4(0.0), int3(0) };
            }
            int2 _244 = as_type<int2>(_188.xy);
            _31 = int4(_31.x, _31.y, _244.x, _244.y);
            int2 _249 = as_type<int2>(_188.zw);
            _34 = int4(_249.x, _249.y, _34.z, _34.w);
        }
        else
        {
            if (_28 >= 4)
            {
                return _15{ float4(0.0), float4(0.0), float4(0.0), int3(0) };
            }
        }
    }
    bool _257 = (_28 & 1) == 1;
    bool _259 = (_28 & 2) == 2;
    float2 _263 = float2(float(_257), float(_259));
    float2 _266 = as_type<float2>(_31.zw);
    float2 _269 = as_type<float2>(_34.xy);
    float2 _277 = float2(_257 ? _269.x : _266.x, _259 ? _269.y : _266.y);
    _15 _286 = _15{ float4(0.0), float4(_263, 0.0, 0.0), _280(_31.y), int3(0) };
    if (_42 == 0)
    {
        _286._m3.x = 1;
        _277 = _266 + (_263 * _269);
    }
    else
    {
        if ((_35 && (_42 == 1)) && ((_31.x & 1) == 1))
        {
            _286._m3.x = 3 + (8 * v_12._m1.z);
        }
        else
        {
            if (_42 == 1)
            {
                float2 _324 = _321(_34.z);
                float2 _327 = _321(_34.w);
                float2 _336 = float2(_257 ? _327.x : _324.x, _259 ? _327.y : _324.y);
                _286._m1 = float4(_336.x, _336.y, _286._m1.z, _286._m1.w);
            }
            else
            {
                if (_35 && (_42 == 2))
                {
                    float _351 = float(_31.x & 1048575) / 65536.0;
                    _286._m3 = int3(2, _34.z, as_type<int>(_351));
                    float2 _371 = ((float2(0.5) - _263) / float2(32.0)) / (v_12._m0.xy * v_12._m2.xy);
                    _277 += _371;
                    _286._m1 = float4((_263 * (_269 - _266)) + _371, _269 - _266) * (_351 / as_type<float>(_34.w));
                }
                else
                {
                    int _389 = v_12._m1.y + (_29 * 2);
                    int _392 = _257 ? (_389 + 2) : (_389 - 2);
                    float2 _394 = float2(0.0);
                    if (_42 == 7)
                    {
                        _394 = _401(_392, v_7);
                    }
                    else
                    {
                        _394 = _401(_389, v_7);
                        if ((_257 && (_42 >= 5)) || ((!_257) && ((_42 == 4) || (_42 == 6))))
                        {
                            _394 = (_394 + _401(_392, v_7)) / float2(2.0);
                            _394 *= fast::min(1.0 / fast::max(dot(_394, _394), 9.9999999747524270787835121154785e-07), 3.0);
                        }
                    }
                    _394 *= as_type<float>(_34.w);
                    _277 = select(_266, _269, bool2(_257)) + select(-_394, _394, bool2(_259));
                    float2 _460 = _321(_34.z) + float2(_259 ? (float(_31.x & 1048575) / 65536.0) : 0.0, 0.0);
                    _286._m1 = float4(_460.x, _460.y, _286._m1.z, _286._m1.w);
                }
            }
        }
    }
    _286._m0 = _93(_277, v_12);
    return _286;
}

static inline __attribute__((always_inline))
_15 _13(int _18, int _19, int4 _20, int4 _21, const device _5& v_7, constant _10& v_12)
{
    return _22(_18, _19, _20, _21, true, v_7, v_12);
}

vertex packed_corners_out packed_corners(packed_corners_in in [[stage_in]], const device _5& v_7 [[buffer(0)]], constant _10& v_12 [[buffer(1)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    packed_corners_out out = {};
    _15 _541 = _13(int(gl_VertexIndex), int(gl_InstanceIndex), in.m_537, in.m_539, v_7, v_12);
    out.gl_Position = _541._m0;
    out.m_546 = _541._m1;
    out.m_548 = _541._m2;
    out.m_551 = _541._m3;
    out.gl_Position.y = -(out.gl_Position.y);    // Invert Y-axis for Metal
    return out;
}

