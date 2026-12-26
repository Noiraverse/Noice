#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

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

struct vs_out
{
    float3 _entryPointOutput_place [[user(locn0)]];
    float3 _entryPointOutput_normal [[user(locn1)]];
    float4 _entryPointOutput_at [[user(locn2)]];
    float4 _entryPointOutput_color [[user(locn3)]];
    float4 gl_Position [[position]];
};

struct vs_in
{
    float3 c_place [[attribute(0)]];
    float3 c_normal [[attribute(1)]];
    float2 c_at [[attribute(2)]];
    float2 c_second [[attribute(3)]];
    float4 c_color [[attribute(4)]];
    float4 c_across [[attribute(5)]];
    float4 c_up [[attribute(6)]];
    float4 c_front [[attribute(7)]];
};

vertex vs_out vs(vs_in in [[stage_in]], constant Values& _72 [[buffer(1)]])
{
    vs_out out = {};
    float4 _284 = float4(float4(in.c_place, 1.0) * float3x4(in.c_across, in.c_up, in.c_front), 1.0) * _72.spot;
    float3x3 _243 = float3x3(in.c_across.xyz, in.c_up.xyz, in.c_front.xyz);
    float3x3 _333 = float3x3(cross(_243[1], _243[2]), cross(_243[2], _243[0]), cross(_243[0], _243[1]));
    float3x3 _244 = _333;
    out.gl_Position = float4(_284.xyz, 1.0) * _72.camera;
    out._entryPointOutput_place = _284.xyz;
    out._entryPointOutput_normal = ((in.c_normal * _333) * float((dot(_243[0], _244[0]) < 0.0) ? (-1) : 1)) * float3x3(_72.spot[0].xyz, _72.spot[1].xyz, _72.spot[2].xyz);
    out._entryPointOutput_at = float4(in.c_at, in.c_second);
    out._entryPointOutput_color = in.c_color;
    return out;
}

