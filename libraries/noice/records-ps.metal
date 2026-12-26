#include <metal_stdlib>
#include <simd/simd.h>

using namespace metal;

struct ps_out
{
    float4 _entryPointOutput [[color(0)]];
};

struct ps_in
{
    float4 d_at [[user(locn0)]];
    float4 d_color [[user(locn1)]];
    uint3 d_what [[user(locn2)]];
};

fragment ps_out ps(ps_in in [[stage_in]], texture2d<float> picture0 [[texture(0)]], texture2d<float> whole0 [[texture(1)]], sampler picture0Smplr [[sampler(0)]], sampler whole0Smplr [[sampler(1)]])
{
    ps_out out = {};
    uint3 _312 = in.d_what;
    float4 _322;
    do
    {
        if (_312.x == 0u)
        {
            _322 = in.d_color * picture0.sample(picture0Smplr, in.d_at.xy, level(0.0));
            break;
        }
        uint _216 = _312.x & 7u;
        uint _219 = _312.x >> uint(3);
        if (_216 == 1u)
        {
            _322 = in.d_color;
            break;
        }
        float2 _321;
        if (_216 == 2u)
        {
            _321 = fma(float2(float(_312.y & 65535u), float(_312.y >> uint(16))), float2(1.52587890625e-05), fast::min(fast::min(in.d_at.xy, in.d_at.zw - in.d_at.xy), float2(as_type<float>(_312.z))));
        }
        else
        {
            _321 = in.d_at.xy;
        }
        float4 _197;
        if (_216 == 3u)
        {
            _197 = whole0.sample(whole0Smplr, _321, level(0.0));
        }
        else
        {
            _197 = picture0.sample(picture0Smplr, _321, level(0.0));
        }
        if (_219 == 2u)
        {
            _197.w = 1.0;
        }
        else
        {
            if (_219 == 1u)
            {
                float _269 = _197.w;
                float4 _271 = _197;
                float3 _274 = _271.xyz / float3(fast::max(_269, 0.001000000047497451305389404296875));
                _197.x = _274.x;
                _197.y = _274.y;
                _197.z = _274.z;
            }
        }
        _322 = in.d_color * _197;
        break;
    } while(false);
    out._entryPointOutput = _322;
    return out;
}

