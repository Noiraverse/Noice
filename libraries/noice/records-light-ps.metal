#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct light_dot_out
{
    float4 _entryPointOutput [[color(0)]];
};

struct light_dot_in
{
    float3 d_at [[user(locn0)]];
    float4 d_color [[user(locn1)]];
};

fragment light_dot_out light_dot(light_dot_in in [[stage_in]], texture2d<float> picture0 [[texture(0)]], sampler picture0Smplr [[sampler(0)]])
{
    light_dot_out out = {};
    float3 _117 = in.d_at;
    float4 _122;
    do
    {
        if (_117.z > 0.5)
        {
            _122 = in.d_color;
            break;
        }
        _122 = in.d_color * picture0.sample(picture0Smplr, in.d_at.xy, level(0.0));
        break;
    } while(false);
    out._entryPointOutput = _122;
    return out;
}

