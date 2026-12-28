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
    float3 _m1;
    float4 _m2;
};

struct _26
{
    float4 _m0;
    float4 _m1;
    float4 _m2;
    int3 _m3;
};

struct light_corners_out
{
    float3 m_563 [[user(locn0)]];
    float4 m_565 [[user(locn1)]];
    float4 gl_Position [[position]];
};

struct light_corners_in
{
    int4 m_553 [[attribute(0)]];
    int4 m_555 [[attribute(1)]];
};

static inline __attribute__((always_inline))
float4 _118(float2 _485, constant _10& v_12)
{
    return float4((_485 * v_12._m0.xy) + v_12._m0.zw, 0.0, 1.0);
}

static inline __attribute__((always_inline))
float3 _122(int _497)
{
    return float3((int3(_497) >> int3(16, 8, 0)) & int3(255)) / float3(255.0);
}

static inline __attribute__((always_inline))
float4 _298(int _509)
{
    return float4(_122(_509), 1.0 - (float(int(uint(_509) >> uint(24))) / 255.0));
}

static inline __attribute__((always_inline))
float2 _337(int _518)
{
    return float2(int2(_518 & 65535, int(uint(_518) >> uint(16)))) / float2(65536.0);
}

static inline __attribute__((always_inline))
float2 _417(int _527, const device _5& v_7)
{
    float2 _537 = as_type<float2>(v_7._m0[_527 + 1].xy) - as_type<float2>(v_7._m0[_527].zw);
    return float2(_537.y, -_537.x) / float2(fast::max(length(_537), 9.9999999747524270787835121154785e-07));
}

static inline __attribute__((always_inline))
_26 _22(int _56, int _57, int4 _58, int4 _61, bool _63, const device _5& v_7, constant _10& v_12)
{
    int4 _59 = _58;
    int4 _62 = _61;
    int _68 = int(uint(_59.x) >> uint(28));
    if (_68 >= 12)
    {
        if (_56 >= 4)
        {
            return _26{ float4(0.0), float4(0.0), float4(0.0), int3(0) };
        }
        int2 _84 = _59.zw;
        int _90 = _59.x & 4095;
        if (_56 == 1)
        {
            _84 = _62.xy;
            _90 = (_59.x >> 12) & 4095;
        }
        else
        {
            if (_56 > 1)
            {
                _84 = _62.zw;
                _90 = ((_59.x >> 24) & 15) + (int(uint(_59.y) >> uint(24)) * 16);
            }
        }
        return _26{ _118(as_type<float2>(_84), v_12), float4(0.0), float4(_122(_59.y), float(_90) / 4095.0), int3(1, 0, 0) };
    }
    if (_68 >= 8)
    {
        int _140 = _59.w;
        int _145 = (_140 >> ((_56 >> 2) * 8)) & 255;
        int _152 = _59.x;
        int _157 = v_12._m1.w + (((_152 & 2147483647) + _145) * 2);
        int _160 = _157 + 1;
        int _167 = _59.z;
        float2 _172 = as_type<float2>(int2(_62[_56 >> 2], _167)) + as_type<float2>(v_7._m0[_157].yz);
        int2 _173 = as_type<int2>(_172);
        _59 = int4(_59.x, _59.y, _173.x, _173.y);
        int2 _186 = as_type<int2>(_172 + select(float2(0.0), as_type<float2>(int2(v_7._m0[_157].w, v_7._m0[_160].x)), bool2(_145 != 0)));
        _62 = int4(_186.x, _186.y, _62.z, _62.w);
        _62 = int4(_62.x, _62.y, v_7._m0[_160].yz.x, v_7._m0[_160].yz.y);
        _59.x = 0;
        _68 = 1;
    }
    else
    {
        if ((_68 == 0) && (_59.x != 0))
        {
            float4 _208 = as_type<float4>(int4(_59.zw, _62.xy));
            int _209 = _56 >> 2;
            if (_209 < 2)
            {
                _208 = float4((_209 == 1) ? ((_208.x + _208.z) - 2.0) : _208.x, _208.y + 2.0, 2.0, _208.w - 4.0);
            }
            else
            {
                _208 = float4(_208.x + 2.0, (_209 == 3) ? ((_208.y + _208.w) - 2.0) : _208.y, _208.z - 4.0, 2.0);
            }
            if ((_208.z <= 0.0) || (_208.w <= 0.0))
            {
                return _26{ float4(0.0), float4(0.0), float4(0.0), int3(0) };
            }
            int2 _263 = as_type<int2>(_208.xy);
            _59 = int4(_59.x, _59.y, _263.x, _263.y);
            int2 _268 = as_type<int2>(_208.zw);
            _62 = int4(_268.x, _268.y, _62.z, _62.w);
        }
        else
        {
            if (_56 >= 4)
            {
                return _26{ float4(0.0), float4(0.0), float4(0.0), int3(0) };
            }
        }
    }
    bool _276 = (_56 & 1) == 1;
    bool _278 = (_56 & 2) == 2;
    float2 _281 = float2(float(_276), float(_278));
    float2 _284 = as_type<float2>(_59.zw);
    float2 _287 = as_type<float2>(_62.xy);
    float2 _295 = float2(_276 ? _287.x : _284.x, _278 ? _287.y : _284.y);
    _26 _304 = _26{ float4(0.0), float4(_281, 0.0, 0.0), _298(_59.y), int3(0) };
    if (_68 == 0)
    {
        _304._m3.x = 1;
        _295 = _284 + (_281 * _287);
    }
    else
    {
        if ((_63 && (_68 == 1)) && ((_59.x & 1) == 1))
        {
            _304._m3.x = 3 + (8 * v_12._m1.z);
        }
        else
        {
            if (_68 == 1)
            {
                float2 _340 = _337(_62.z);
                float2 _343 = _337(_62.w);
                float2 _352 = float2(_276 ? _343.x : _340.x, _278 ? _343.y : _340.y);
                _304._m1 = float4(_352.x, _352.y, _304._m1.z, _304._m1.w);
            }
            else
            {
                if (_63 && (_68 == 2))
                {
                    float _367 = float(_59.x & 1048575) / 65536.0;
                    _304._m3 = int3(2, _62.z, as_type<int>(_367));
                    float2 _387 = ((float2(0.5) - _281) / float2(32.0)) / (v_12._m0.xy * v_12._m2.xy);
                    _295 += _387;
                    _304._m1 = float4((_281 * (_287 - _284)) + _387, _287 - _284) * (_367 / as_type<float>(_62.w));
                }
                else
                {
                    int _405 = v_12._m1.y + (_57 * 2);
                    int _408 = _276 ? (_405 + 2) : (_405 - 2);
                    float2 _410 = float2(0.0);
                    if (_68 == 7)
                    {
                        _410 = _417(_408, v_7);
                    }
                    else
                    {
                        _410 = _417(_405, v_7);
                        if ((_276 && (_68 >= 5)) || ((!_276) && ((_68 == 4) || (_68 == 6))))
                        {
                            _410 = (_410 + _417(_408, v_7)) / float2(2.0);
                            _410 *= fast::min(1.0 / fast::max(dot(_410, _410), 9.9999999747524270787835121154785e-07), 3.0);
                        }
                    }
                    _410 *= as_type<float>(_62.w);
                    _295 = select(_284, _287, bool2(_276)) + select(-_410, _410, bool2(_278));
                    float2 _476 = _337(_62.z) + float2(_278 ? (float(_59.x & 1048575) / 65536.0) : 0.0, 0.0);
                    _304._m1 = float4(_476.x, _476.y, _304._m1.z, _304._m1.w);
                }
            }
        }
    }
    _304._m0 = _118(_295, v_12);
    return _304;
}

static inline __attribute__((always_inline))
_15 _13(int _18, int _19, int4 _20, int4 _21, const device _5& v_7, constant _10& v_12)
{
    _26 _28 = _22(_18, _19, _20, _21, false, v_7, v_12);
    return _15{ _28._m0, float3(_28._m1.xy, float(_28._m3.x == 1)), _28._m2 };
}

vertex light_corners_out light_corners(light_corners_in in [[stage_in]], const device _5& v_7 [[buffer(0)]], constant _10& v_12 [[buffer(1)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    light_corners_out out = {};
    _15 _557 = _13(int(gl_VertexIndex), int(gl_InstanceIndex), in.m_553, in.m_555, v_7, v_12);
    out.gl_Position = _557._m0;
    out.m_563 = _557._m1;
    out.m_565 = _557._m2;
    out.gl_Position.y = -(out.gl_Position.y);    // Invert Y-axis for Metal
    return out;
}

