#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct bones
{
    uint _data[1];
};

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
    float3 paint;
    float4 numbers[2];
    float4 color;
    float4 glow;
    float4 look;
    float4 light;
    float4 kinds;
    float4 ways[12];
    float4 coat;
    float4 sheen;
    float4 tint;
    float4 thrown_back;
};

struct vs_bones_out
{
    float3 _entryPointOutput_place [[user(locn0)]];
    float3 _entryPointOutput_normal [[user(locn1)]];
    float4 _entryPointOutput_at [[user(locn2)]];
    float4 _entryPointOutput_color [[user(locn3)]];
    float4 gl_Position [[position]];
};

struct vs_bones_in
{
    float3 c_place [[attribute(0)]];
    float3 c_normal [[attribute(1)]];
    float2 c_at [[attribute(2)]];
    float2 c_second [[attribute(3)]];
    float4 c_color [[attribute(4)]];
    uint4 c_on [[attribute(5)]];
    float4 c_much [[attribute(6)]];
};

vertex vs_bones_out vs_bones(vs_bones_in in [[stage_in]], const device bones& bones_1 [[buffer(0)]], constant Values& _176 [[buffer(1)]])
{
    vs_bones_out out = {};
    uint4 _593 = in.c_on;
    float4 _594 = in.c_much;
    float3x4 _335 = float3x4(float4(0.0), float4(0.0), float4(0.0));
    for (int _604 = 0; _604 < 4; _604++)
    {
        uint _355 = _593[_604] * 48u;
        int _360 = int(_355 >> uint(2));
        int _380 = int((_355 + 16u) >> uint(2));
        int _400 = int((_355 + 32u) >> uint(2));
        float3x4 _434 = float3x4(as_type<float4>(uint4(bones_1._data[_360], bones_1._data[_360 + 1], bones_1._data[_360 + 2], bones_1._data[_360 + 3])), as_type<float4>(uint4(bones_1._data[_380], bones_1._data[_380 + 1], bones_1._data[_380 + 2], bones_1._data[_380 + 3])), as_type<float4>(uint4(bones_1._data[_400], bones_1._data[_400 + 1], bones_1._data[_400 + 2], bones_1._data[_400 + 3]))) * _594[_604];
        _335 = float3x4(_335[0] + _434[0], _335[1] + _434[1], _335[2] + _434[2]);
    }
    float4 _464 = float4(float4(in.c_place, 1.0) * _335, 1.0) * _176.spot;
    float3x3 _511 = float3x3(cross(_335[1].xyz, _335[2].xyz), cross(_335[2].xyz, _335[0].xyz), cross(_335[0].xyz, _335[1].xyz));
    float3x3 _343 = _511;
    out.gl_Position = float4(_464.xyz, 1.0) * _176.camera;
    out._entryPointOutput_place = _464.xyz;
    out._entryPointOutput_normal = ((in.c_normal * _511) * float((dot(_335[0].xyz, _343[0]) < 0.0) ? (-1) : 1)) * float3x3(_176.spot[0].xyz, _176.spot[1].xyz, _176.spot[2].xyz);
    out._entryPointOutput_at = float4(in.c_at, in.c_second);
    out._entryPointOutput_color = in.c_color;
    return out;
}

