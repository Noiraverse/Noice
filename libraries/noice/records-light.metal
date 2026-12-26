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

struct light_out
{
    float3 _entryPointOutput_at [[user(locn0)]];
    float4 _entryPointOutput_color [[user(locn1)]];
    float4 gl_Position [[position]];
};

struct light_in
{
    uint4 what [[attribute(0)]];
    uint4 rest [[attribute(1)]];
};

vertex light_out light(light_in in [[stage_in]], const device lists& lists_1 [[buffer(0)]], constant Frame& _196 [[buffer(1)]], uint gl_VertexIndex [[vertex_id]], uint gl_InstanceIndex [[instance_id]])
{
    light_out out = {};
    uint4 _841 = in.what;
    uint4 _842 = in.rest;
    uint3 _1742;
    float4 _1743;
    float4 _1744;
    float4 _1745;
    do
    {
        uint _907 = _841.x;
        uint _908 = _907 >> uint(28);
        if (_908 >= 12u)
        {
            if (gl_VertexIndex >= 4u)
            {
                _1745 = float4(0.0);
                _1744 = float4(0.0);
                _1743 = float4(0.0);
                _1742 = uint3(0u);
                break;
            }
            uint3 _1686 = uint3(0u);
            _1686.x = 1u;
            _1745 = float4(fma(as_type<float2>(select(select(_842.zw, _842.xy, bool2(gl_VertexIndex == 1u)), _841.zw, bool2(gl_VertexIndex == 0u))), _196.area.xy, _196.area.zw), 0.0, 1.0);
            _1744 = float4(0.0);
            _1743 = float4(float3((uint3(_841.y) >> uint3(16u, 8u, 0u)) & uint3(255u)) * float3(0.0039215688593685626983642578125), float((gl_VertexIndex == 0u) ? (_841.x & 4095u) : ((gl_VertexIndex == 1u) ? ((_841.x >> uint(12)) & 4095u) : (((_841.x >> uint(24)) & 15u) + ((_841.y >> uint(24)) * 16u)))) * 0.00024420025874860584735870361328125);
            _1742 = _1686;
            break;
        }
        uint _1733;
        if (_908 >= 8u)
        {
            uint _989 = _841.w;
            uint _994 = (_989 >> ((gl_VertexIndex / 4u) * 8u)) & 255u;
            uint _998 = _841.x;
            uint _1004 = (_196.from.w + (((_998 & 2147483647u) + _994) * 2u)) * 16u;
            int _1007 = int((_1004 + 4u) >> uint(2));
            float4 _1024 = as_type<float4>(uint4(lists_1._data[_1007], lists_1._data[_1007 + 1], lists_1._data[_1007 + 2], lists_1._data[_1007 + 3]));
            uint4 _1025 = _842;
            uint _1031 = _841.z;
            float2 _1036 = float2(as_type<float4>(_1025)[gl_VertexIndex / 4u], as_type<float>(_1031)) + _1024.xy;
            uint2 _1038 = as_type<uint2>(_1036);
            _841.z = _1038.x;
            _841.w = _1038.y;
            uint2 _1051 = as_type<uint2>(_1036 + select(float2(0.0), _1024.zw, bool2(_994 != 0u)));
            _842.x = _1051.x;
            _842.y = _1051.y;
            int _1058 = int((_1004 + 20u) >> uint(2));
            _842.z = lists_1._data[_1058];
            _842.w = lists_1._data[_1058 + 1];
            _841.x = 0u;
            _1733 = 1u;
        }
        else
        {
            if ((_908 == 0u) && (_841.x != 0u))
            {
                float4 _882 = as_type<float4>(uint4(_841.zw, _842.xy));
                uint _1091 = gl_VertexIndex / 4u;
                if (_1091 < 2u)
                {
                    _882 = float4((_1091 != 0u) ? ((_882.x + _882.z) - 2.0) : _882.x, _882.y + 2.0, 2.0, _882.w - 4.0);
                }
                else
                {
                    _882 = float4(_882.x + 2.0, (_1091 == 3u) ? ((_882.y + _882.w) - 2.0) : _882.y, _882.z - 4.0, 2.0);
                }
                if ((_882.z <= 0.0) || (_882.w <= 0.0))
                {
                    _1745 = float4(0.0);
                    _1744 = float4(0.0);
                    _1743 = float4(0.0);
                    _1742 = uint3(0u);
                    break;
                }
                uint2 _1144 = as_type<uint2>(_882.xy);
                _841.z = _1144.x;
                _841.w = _1144.y;
                uint2 _1151 = as_type<uint2>(_882.zw);
                _842.x = _1151.x;
                _842.y = _1151.y;
            }
            else
            {
                if (gl_VertexIndex >= 4u)
                {
                    _1745 = float4(0.0);
                    _1744 = float4(0.0);
                    _1743 = float4(0.0);
                    _1742 = uint3(0u);
                    break;
                }
            }
            _1733 = _908;
        }
        uint _1164 = gl_VertexIndex & 3u;
        float2 _1174 = as_type<float2>(_841.zw);
        float2 _886 = _1174;
        float2 _1177 = as_type<float2>(_842.xy);
        float2 _887 = _1177;
        uint3 _1700 = uint3(uint(_1733 == 0u), 0u, 0u);
        float4 _1698 = float4(float(_1164 & 1u), float(_1164 >> uint(1)), 0.0, 0.0);
        float2 _1738;
        if (_1733 == 0u)
        {
            _1738 = float2(((_1164 & 1u) != 0u) ? (_886.x + _887.x) : _886.x, ((_1164 >> uint(1)) != 0u) ? (_886.y + _887.y) : _886.y);
        }
        else
        {
            float2 _1740;
            if (_1733 == 1u)
            {
                float2 _890 = float2(float(_842.z & 65535u), float(_842.z >> uint(16))) * float2(1.52587890625e-05);
                float2 _892 = float2(float(_842.w & 65535u), float(_842.w >> uint(16))) * float2(1.52587890625e-05);
                _1698.x = ((_1164 & 1u) != 0u) ? _892.x : _890.x;
                _1698.y = ((_1164 >> uint(1)) != 0u) ? _892.y : _890.y;
                _1740 = float2(((_1164 & 1u) != 0u) ? _887.x : _886.x, ((_1164 >> uint(1)) != 0u) ? _887.y : _886.y);
            }
            else
            {
                uint _1357 = _196.from.y + (gl_InstanceIndex * 2u);
                int _1493 = int(((_1357 * 16u) + 8u) >> uint(2));
                int _1506 = int(((_1357 * 16u) + 16u) >> uint(2));
                float4 _1520 = float4(as_type<float2>(uint2(lists_1._data[_1493], lists_1._data[_1493 + 1])), as_type<float2>(uint2(lists_1._data[_1506], lists_1._data[_1506 + 1])));
                float2 _1525 = _1520.zw - _1520.xy;
                float2 _1487 = _1525;
                float2 _1536 = float2(_1487.y, -_1487.x) / float2(fast::max(length(_1525), 9.9999999747524270787835121154785e-07));
                bool _1362 = (_1164 & 1u) != 0u;
                float2 _1736;
                if (_1733 == 7u)
                {
                    uint _1371 = _1362 ? (_1357 + 2u) : (_1357 - 2u);
                    int _1546 = int(((_1371 * 16u) + 8u) >> uint(2));
                    int _1559 = int(((_1371 * 16u) + 16u) >> uint(2));
                    float4 _1573 = float4(as_type<float2>(uint2(lists_1._data[_1546], lists_1._data[_1546 + 1])), as_type<float2>(uint2(lists_1._data[_1559], lists_1._data[_1559 + 1])));
                    float2 _1578 = _1573.zw - _1573.xy;
                    float2 _1540 = _1578;
                    _1736 = float2(_1540.y, -_1540.x) / float2(fast::max(length(_1578), 9.9999999747524270787835121154785e-07));
                }
                else
                {
                    float2 _1737;
                    if (_1362 ? (_1733 >= 5u) : ((_1733 == 4u) || (_1733 == 6u)))
                    {
                        uint _1390 = _1362 ? (_1357 + 2u) : (_1357 - 2u);
                        int _1599 = int(((_1390 * 16u) + 8u) >> uint(2));
                        int _1612 = int(((_1390 * 16u) + 16u) >> uint(2));
                        float4 _1626 = float4(as_type<float2>(uint2(lists_1._data[_1599], lists_1._data[_1599 + 1])), as_type<float2>(uint2(lists_1._data[_1612], lists_1._data[_1612 + 1])));
                        float2 _1631 = _1626.zw - _1626.xy;
                        float2 _1593 = _1631;
                        float2 _1394 = (_1536 + (float2(_1593.y, -_1593.x) / float2(fast::max(length(_1631), 9.9999999747524270787835121154785e-07)))) * float2(0.5);
                        _1737 = _1394 * fast::min(1.0 / fast::max(dot(_1394, _1394), 9.9999999747524270787835121154785e-07), 3.0);
                    }
                    else
                    {
                        _1737 = _1536;
                    }
                    _1736 = _1737;
                }
                float2 _1409 = _1736 * as_type<float>(_842.w);
                float2 _1437 = fma(float2(float(_842.z & 65535u), float(_842.z >> uint(16))), float2(1.52587890625e-05), float2(((_1164 >> uint(1)) != 0u) ? (float(_841.x & 1048575u) * 1.52587890625e-05) : 0.0, 0.0));
                _1698.x = _1437.x;
                _1698.y = _1437.y;
                _1740 = select(_1174, _1177, bool2(_1362)) + select(-_1409, _1409, bool2((_1164 >> uint(1)) != 0u));
            }
            _1738 = _1740;
        }
        _1745 = float4(fma(_1738, _196.area.xy, _196.area.zw), 0.0, 1.0);
        _1744 = _1698;
        _1743 = float4(float3((uint3(_841.y) >> uint3(16u, 8u, 0u)) & uint3(255u)) * float3(0.0039215688593685626983642578125), fma(-float(_841.y >> uint(24)), 0.0039215688593685626983642578125, 1.0));
        _1742 = _1700;
        break;
    } while(false);
    uint3 _1714 = _1742;
    out.gl_Position = _1745;
    out._entryPointOutput_at = float3(_1744.xy, float(_1714.x == 1u));
    out._entryPointOutput_color = _1743;
    out.gl_Position.y = -(out.gl_Position.y);    // Invert Y-axis for Metal
    return out;
}

