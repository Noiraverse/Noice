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

struct _packed_out
{
    float4 _entryPointOutput_at [[user(locn0)]];
    float4 _entryPointOutput_color [[user(locn1)]];
    uint3 _entryPointOutput_what [[user(locn2)]];
    float4 gl_Position [[position]];
};

struct _packed_in
{
    uint4 what [[attribute(0)]];
    uint4 rest [[attribute(1)]];
};

vertex _packed_out packed_corners(_packed_in in [[stage_in]], const device lists& lists_1 [[buffer(0)]], constant Frame& _194 [[buffer(1)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    _packed_out out = {};
    uint4 _820 = in.what;
    uint4 _821 = in.rest;
    uint3 _1688;
    float4 _1689;
    float4 _1690;
    float4 _1691;
    do
    {
        uint _867 = _820.x;
        uint _868 = _867 >> uint(28);
        if (_868 >= 12u)
        {
            if (gl_VertexIndex >= 4u)
            {
                _1691 = float4(0.0);
                _1690 = float4(0.0);
                _1689 = float4(0.0);
                _1688 = uint3(0u);
                break;
            }
            uint3 _1646 = uint3(0u);
            _1646.x = 1u;
            _1691 = float4(fma(as_type<float2>(select(select(_821.zw, _821.xy, bool2(gl_VertexIndex == 1u)), _820.zw, bool2(gl_VertexIndex == 0u))), _194.area.xy, _194.area.zw), 0.0, 1.0);
            _1690 = float4(0.0);
            _1689 = float4(float3((uint3(_820.y) >> uint3(16u, 8u, 0u)) & uint3(255u)) * float3(0.0039215688593685626983642578125), float((gl_VertexIndex == 0u) ? (_820.x & 4095u) : ((gl_VertexIndex == 1u) ? ((_820.x >> uint(12)) & 4095u) : (((_820.x >> uint(24)) & 15u) + ((_820.y >> uint(24)) * 16u)))) * 0.00024420025874860584735870361328125);
            _1688 = _1646;
            break;
        }
        uint _1679;
        if (_868 >= 8u)
        {
            uint _949 = _820.w;
            uint _954 = (_949 >> ((gl_VertexIndex / 4u) * 8u)) & 255u;
            uint _958 = _820.x;
            uint _964 = (_194.from.w + (((_958 & 2147483647u) + _954) * 2u)) * 16u;
            int _967 = int((_964 + 4u) >> uint(2));
            float4 _984 = as_type<float4>(uint4(lists_1._data[_967], lists_1._data[_967 + 1], lists_1._data[_967 + 2], lists_1._data[_967 + 3]));
            uint4 _985 = _821;
            uint _991 = _820.z;
            float2 _996 = float2(as_type<float4>(_985)[gl_VertexIndex / 4u], as_type<float>(_991)) + _984.xy;
            uint2 _998 = as_type<uint2>(_996);
            _820.z = _998.x;
            _820.w = _998.y;
            uint2 _1011 = as_type<uint2>(_996 + select(float2(0.0), _984.zw, bool2(_954 != 0u)));
            _821.x = _1011.x;
            _821.y = _1011.y;
            int _1018 = int((_964 + 20u) >> uint(2));
            _821.z = lists_1._data[_1018];
            _821.w = lists_1._data[_1018 + 1];
            _820.x = 0u;
            _1679 = 1u;
        }
        else
        {
            if ((_868 == 0u) && (_820.x != 0u))
            {
                float4 _842 = as_type<float4>(uint4(_820.zw, _821.xy));
                uint _1051 = gl_VertexIndex / 4u;
                if (_1051 < 2u)
                {
                    _842 = float4((_1051 != 0u) ? ((_842.x + _842.z) - 2.0) : _842.x, _842.y + 2.0, 2.0, _842.w - 4.0);
                }
                else
                {
                    _842 = float4(_842.x + 2.0, (_1051 == 3u) ? ((_842.y + _842.w) - 2.0) : _842.y, _842.z - 4.0, 2.0);
                }
                if ((_842.z <= 0.0) || (_842.w <= 0.0))
                {
                    _1691 = float4(0.0);
                    _1690 = float4(0.0);
                    _1689 = float4(0.0);
                    _1688 = uint3(0u);
                    break;
                }
                uint2 _1104 = as_type<uint2>(_842.xy);
                _820.z = _1104.x;
                _820.w = _1104.y;
                uint2 _1111 = as_type<uint2>(_842.zw);
                _821.x = _1111.x;
                _821.y = _1111.y;
            }
            else
            {
                if (gl_VertexIndex >= 4u)
                {
                    _1691 = float4(0.0);
                    _1690 = float4(0.0);
                    _1689 = float4(0.0);
                    _1688 = uint3(0u);
                    break;
                }
            }
            _1679 = _868;
        }
        uint _1124 = gl_VertexIndex & 3u;
        float _1127 = float(_1124 & 1u);
        float _1130 = float(_1124 >> uint(1));
        float2 _1131 = float2(_1127, _1130);
        float2 _1134 = as_type<float2>(_820.zw);
        float2 _846 = _1134;
        float2 _1137 = as_type<float2>(_821.xy);
        float2 _847 = _1137;
        float2 _1154 = float2(((_1124 & 1u) != 0u) ? _847.x : _846.x, ((_1124 >> uint(1)) != 0u) ? _847.y : _846.y);
        uint3 _1660 = uint3(uint(_1679 == 0u), 0u, 0u);
        float4 _1658 = float4(_1127, _1130, 0.0, 0.0);
        float2 _1684;
        if (_1679 == 0u)
        {
            _1684 = float2(((_1124 & 1u) != 0u) ? (_846.x + _847.x) : _846.x, ((_1124 >> uint(1)) != 0u) ? (_846.y + _847.y) : _846.y);
        }
        else
        {
            float2 _1685;
            if ((true && (_1679 == 1u)) && ((_820.x & 1u) != 0u))
            {
                _1660.x = 3u + (8u * _194.from.z);
                _1685 = _1154;
            }
            else
            {
                float2 _1686;
                if (_1679 == 1u)
                {
                    float2 _850 = float2(float(_821.z & 65535u), float(_821.z >> uint(16))) * float2(1.52587890625e-05);
                    float2 _852 = float2(float(_821.w & 65535u), float(_821.w >> uint(16))) * float2(1.52587890625e-05);
                    _1658.x = ((_1124 & 1u) != 0u) ? _852.x : _850.x;
                    _1658.y = ((_1124 >> uint(1)) != 0u) ? _852.y : _850.y;
                    _1686 = _1154;
                }
                else
                {
                    float2 _1687;
                    if (true && (_1679 == 2u))
                    {
                        float _1267 = float(_820.x & 1048575u) * 1.52587890625e-05;
                        _1660 = uint3(2u, _821.z, as_type<uint>(_1267));
                        float2 _1286 = ((float2(0.5) - _1131) * float2(0.03125)) / (_194.area.xy * _194.dots.xy);
                        _1658 = float4(fma(_1131, _1137 - _1134, _1286), _1137 - _1134) * (_1267 / as_type<float>(_821.w));
                        _1687 = _1154 + _1286;
                    }
                    else
                    {
                        uint _1317 = _194.from.y + (gl_InstanceIndex * 2u);
                        int _1453 = int(((_1317 * 16u) + 8u) >> uint(2));
                        int _1466 = int(((_1317 * 16u) + 16u) >> uint(2));
                        float4 _1480 = float4(as_type<float2>(uint2(lists_1._data[_1453], lists_1._data[_1453 + 1])), as_type<float2>(uint2(lists_1._data[_1466], lists_1._data[_1466 + 1])));
                        float2 _1485 = _1480.zw - _1480.xy;
                        float2 _1447 = _1485;
                        float2 _1496 = float2(_1447.y, -_1447.x) / float2(fast::max(length(_1485), 9.9999999747524270787835121154785e-07));
                        bool _1322 = (_1124 & 1u) != 0u;
                        float2 _1682;
                        if (_1679 == 7u)
                        {
                            uint _1331 = _1322 ? (_1317 + 2u) : (_1317 - 2u);
                            int _1506 = int(((_1331 * 16u) + 8u) >> uint(2));
                            int _1519 = int(((_1331 * 16u) + 16u) >> uint(2));
                            float4 _1533 = float4(as_type<float2>(uint2(lists_1._data[_1506], lists_1._data[_1506 + 1])), as_type<float2>(uint2(lists_1._data[_1519], lists_1._data[_1519 + 1])));
                            float2 _1538 = _1533.zw - _1533.xy;
                            float2 _1500 = _1538;
                            _1682 = float2(_1500.y, -_1500.x) / float2(fast::max(length(_1538), 9.9999999747524270787835121154785e-07));
                        }
                        else
                        {
                            float2 _1683;
                            if (_1322 ? (_1679 >= 5u) : ((_1679 == 4u) || (_1679 == 6u)))
                            {
                                uint _1350 = _1322 ? (_1317 + 2u) : (_1317 - 2u);
                                int _1559 = int(((_1350 * 16u) + 8u) >> uint(2));
                                int _1572 = int(((_1350 * 16u) + 16u) >> uint(2));
                                float4 _1586 = float4(as_type<float2>(uint2(lists_1._data[_1559], lists_1._data[_1559 + 1])), as_type<float2>(uint2(lists_1._data[_1572], lists_1._data[_1572 + 1])));
                                float2 _1591 = _1586.zw - _1586.xy;
                                float2 _1553 = _1591;
                                float2 _1354 = (_1496 + (float2(_1553.y, -_1553.x) / float2(fast::max(length(_1591), 9.9999999747524270787835121154785e-07)))) * float2(0.5);
                                _1683 = _1354 * fast::min(1.0 / fast::max(dot(_1354, _1354), 9.9999999747524270787835121154785e-07), 3.0);
                            }
                            else
                            {
                                _1683 = _1496;
                            }
                            _1682 = _1683;
                        }
                        float2 _1369 = _1682 * as_type<float>(_821.w);
                        float2 _1397 = fma(float2(float(_821.z & 65535u), float(_821.z >> uint(16))), float2(1.52587890625e-05), float2(((_1124 >> uint(1)) != 0u) ? (float(_820.x & 1048575u) * 1.52587890625e-05) : 0.0, 0.0));
                        _1658.x = _1397.x;
                        _1658.y = _1397.y;
                        _1687 = select(_1134, _1137, bool2(_1322)) + select(-_1369, _1369, bool2((_1124 >> uint(1)) != 0u));
                    }
                    _1686 = _1687;
                }
                _1685 = _1686;
            }
            _1684 = _1685;
        }
        _1691 = float4(fma(_1684, _194.area.xy, _194.area.zw), 0.0, 1.0);
        _1690 = _1658;
        _1689 = float4(float3((uint3(_820.y) >> uint3(16u, 8u, 0u)) & uint3(255u)) * float3(0.0039215688593685626983642578125), fma(-float(_820.y >> uint(24)), 0.0039215688593685626983642578125, 1.0));
        _1688 = _1660;
        break;
    } while(false);
    out.gl_Position = _1691;
    out._entryPointOutput_at = _1690;
    out._entryPointOutput_color = _1689;
    out._entryPointOutput_what = _1688;
    out.gl_Position.y = -(out.gl_Position.y);    // Invert Y-axis for Metal
    return out;
}

