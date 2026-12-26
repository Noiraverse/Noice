#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct lists
{
    uint _data[1];
};

struct Frame
{
    float4 area;
    uint4 from;
    float4 dots;
};

struct vs_out
{
    float4 _entryPointOutput_at [[user(locn0)]];
    float4 _entryPointOutput_color [[user(locn1)]];
    uint3 _entryPointOutput_what [[user(locn2)]];
    float4 gl_Position [[position]];
};

vertex vs_out vs(const device lists& lists_1 [[buffer(0)]], constant Frame& _62 [[buffer(1)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    vs_out out = {};
    int _490 = int((((_62.from.y + _62.from.x) + gl_InstanceIndex) * 16u) >> uint(2));
    uint4 _454 = uint4(lists_1._data[_490], lists_1._data[_490 + 1], lists_1._data[_490 + 2], lists_1._data[_490 + 3]);
    uint _509 = _454.x & 7u;
    uint _512 = _454.x >> uint(3);
    float _516 = float(gl_VertexIndex & 1u);
    float _519 = float(gl_VertexIndex >> uint(1));
    float4 _538 = float4(float3((uint3(_454.y) >> uint3(16u, 8u, 0u)) & uint3(255u)) * float3(0.0039215688593685626983642578125), fma(-float(_454.y >> uint(24)), 0.0039215688593685626983642578125, 1.0));
    float4 _461 = float4(_516, _519, 0.0, 0.0);
    uint3 _926 = uint3(uint(_509 == 0u) + (8u * _62.from.z), 0u, 0u);
    float2 _941;
    float4 _946;
    if (_509 == 1u)
    {
        int _790 = int((_512 * 16u) >> uint(2));
        float4 _807 = as_type<float4>(uint4(lists_1._data[_790], lists_1._data[_790 + 1], lists_1._data[_790 + 2], lists_1._data[_790 + 3]));
        float4 _463 = _807;
        int _813 = int(((_512 + 1u) * 16u) >> uint(2));
        float4 _830 = as_type<float4>(uint4(lists_1._data[_813], lists_1._data[_813 + 1], lists_1._data[_813 + 2], lists_1._data[_813 + 3]));
        float4 _465 = _830;
        _461.x = ((gl_VertexIndex & 1u) != 0u) ? _465.z : _465.x;
        _461.y = ((gl_VertexIndex >> uint(1)) != 0u) ? _465.w : _465.y;
        if (_465.w < 0.0)
        {
            uint2 _468 = uint2((_830.xy * 65536.0) + float2(0.5));
            _926 = uint3(2u + (8u * _62.from.z), _468.x + (_468.y << uint(16)), as_type<uint>(_465.z));
            _461 = float4(float2(_516, _519) * (_807.zw - _807.xy), _807.zw - _807.xy) * (_465.z / (-_465.w));
        }
        _946 = _538;
        _941 = float2(((gl_VertexIndex & 1u) != 0u) ? _463.z : _463.x, ((gl_VertexIndex >> uint(1)) != 0u) ? _463.w : _463.y);
    }
    else
    {
        float2 _943;
        float4 _948;
        if ((_509 == 2u) || (_509 == 4u))
        {
            uint _659 = _512 + (min(gl_VertexIndex, 2u) * 2u);
            int _836 = int((_659 * 16u) >> uint(2));
            float4 _853 = as_type<float4>(uint4(lists_1._data[_836], lists_1._data[_836 + 1], lists_1._data[_836 + 2], lists_1._data[_836 + 3]));
            int _859 = int(((_659 + 1u) * 16u) >> uint(2));
            float4 _876 = as_type<float4>(uint4(lists_1._data[_859], lists_1._data[_859 + 1], lists_1._data[_859 + 2], lists_1._data[_859 + 3]));
            _461.x = _876.z;
            _461.y = _876.w;
            if (_509 == 4u)
            {
                _926.x = 1u;
            }
            _948 = float4(_853.zw, _876.xy);
            _943 = _853.xy;
        }
        else
        {
            float2 _945;
            if (_509 == 3u)
            {
                int _882 = int(((_512 + (gl_VertexIndex >> uint(1))) * 16u) >> uint(2));
                float4 _899 = as_type<float4>(uint4(lists_1._data[_882], lists_1._data[_882 + 1], lists_1._data[_882 + 2], lists_1._data[_882 + 3]));
                float _713 = float(_454.z >> uint(16)) + 0.5;
                float2 _733 = float2(((gl_VertexIndex >> uint(1)) != 0u) ? (_713 + float(_454.w >> uint(16))) : _713, float(_454.z & 65535u) + 0.5) / float2(float(_454.w & 65535u));
                _461.x = _733.x;
                _461.y = _733.y;
                _945 = select(_899.xy, _899.zw, bool2((gl_VertexIndex & 1u) != 0u));
            }
            else
            {
                int _905 = int((_512 * 16u) >> uint(2));
                float4 _478 = as_type<float4>(uint4(lists_1._data[_905], lists_1._data[_905 + 1], lists_1._data[_905 + 2], lists_1._data[_905 + 3]));
                _945 = float2(((gl_VertexIndex & 1u) != 0u) ? (_478.x + _478.z) : _478.x, ((gl_VertexIndex >> uint(1)) != 0u) ? (_478.y + _478.w) : _478.y);
            }
            _948 = _538;
            _943 = _945;
        }
        _946 = _948;
        _941 = _943;
    }
    out.gl_Position = float4(fma(_941, _62.area.xy, _62.area.zw), 0.0, 1.0);
    out._entryPointOutput_at = _461;
    out._entryPointOutput_color = _946;
    out._entryPointOutput_what = _926;
    out.gl_Position.y = -(out.gl_Position.y);    // Invert Y-axis for Metal
    return out;
}

