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

struct list_corners_out
{
    float4 m_270 [[user(locn0)]];
    float4 m_272 [[user(locn1)]];
    int3 m_275 [[user(locn2)]];
    float4 gl_Position [[position]];
};

static inline __attribute__((always_inline))
float3 _219(int _249)
{
    return float3((int3(_249) >> int3(16, 8, 0)) & int3(255)) / float3(255.0);
}

static inline __attribute__((always_inline))
float4 _60(int _218)
{
    return float4(_219(_218), 1.0 - (float(int(uint(_218) >> uint(24))) / 255.0));
}

static inline __attribute__((always_inline))
float4 _75(int _230, const device _5& v_7)
{
    return as_type<float4>(v_7._m0[_230]);
}

static inline __attribute__((always_inline))
float4 _212(float2 _236, constant _10& v_12)
{
    return float4((_236 * v_12._m0.xy) + v_12._m0.zw, 0.0, 1.0);
}

static inline __attribute__((always_inline))
_15 _13(int _18, int _19, const device _5& v_7, constant _10& v_12)
{
    int _31 = (v_12._m1.y + v_12._m1.x) + _19;
    int _36 = v_7._m0[_31].x & 7;
    int _39 = int(uint(v_7._m0[_31].x) >> uint(3));
    bool _42 = (_18 & 1) == 1;
    bool _44 = _18 >= 2;
    float2 _50 = float2(float(_42), float(_44));
    float2 _52 = float2(0.0);
    int _58 = 8 * v_12._m1.z;
    _15 _69 = _15{ float4(0.0), float4(_50, 0.0, 0.0), _60(v_7._m0[_31].y), int3(int(_36 == 0) + _58, 0, 0) };
    if (_36 == 1)
    {
        float4 _76 = _75(_39, v_7);
        float4 _78 = _75(_39 + 1, v_7);
        _52 = float2(_42 ? _76.z : _76.x, _44 ? _76.w : _76.y);
        float2 _95 = float2(_42 ? _78.z : _78.x, _44 ? _78.w : _78.y);
        _69._m1 = float4(_95.x, _95.y, _69._m1.z, _69._m1.w);
        if (_78.w < 0.0)
        {
            int2 _109 = int2((_78.xy * 65536.0) + float2(0.5));
            _69._m3 = int3(2 + _58, _109.x + (_109.y << 16), as_type<int>(_78.z));
            _69._m1 = float4(_50 * (_76.zw - _76.xy), _76.zw - _76.xy) * (_78.z / (-_78.w));
        }
    }
    else
    {
        if ((_36 == 2) || (_36 == 4))
        {
            int _145 = _39 + (min(_18, 2) * 2);
            float4 _146 = _75(_145, v_7);
            float4 _148 = _75(_145 + 1, v_7);
            _52 = _146.xy;
            _69._m2 = float4(_146.zw, _148.xy);
            float2 _156 = _148.zw;
            _69._m1 = float4(_156.x, _156.y, _69._m1.z, _69._m1.w);
            if (_36 == 4)
            {
                _69._m3.x = 1;
            }
        }
        else
        {
            if (_36 == 3)
            {
                float4 _171 = _75(_39 + int(_44), v_7);
                _52 = select(_171.xy, _171.zw, bool2(_42));
                float _185 = float(int(uint(v_7._m0[_31].z) >> uint(16))) + 0.5;
                if (_44)
                {
                    _185 += float(int(uint(v_7._m0[_31].w) >> uint(16)));
                }
                float2 _203 = float2(_185, float(v_7._m0[_31].z & 65535) + 0.5) / float2(float(v_7._m0[_31].w & 65535));
                _69._m1 = float4(_203.x, _203.y, _69._m1.z, _69._m1.w);
            }
            else
            {
                float4 _206 = _75(_39, v_7);
                _52 = _206.xy + (_50 * _206.zw);
            }
        }
    }
    _69._m0 = _212(_52, v_12);
    return _69;
}

vertex list_corners_out list_corners(const device _5& v_7 [[buffer(0)]], constant _10& v_12 [[buffer(1)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    list_corners_out out = {};
    _15 _265 = _13(int(gl_VertexIndex), int(gl_InstanceIndex), v_7, v_12);
    out.gl_Position = _265._m0;
    out.m_270 = _265._m1;
    out.m_272 = _265._m2;
    out.m_275 = _265._m3;
    out.gl_Position.y = -(out.gl_Position.y);    // Invert Y-axis for Metal
    return out;
}

