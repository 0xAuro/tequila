#ifndef QUAD_MASK
// BINDS: 85ed18b5b15755e7
#else
// BINDS: a58ee91424c27302
#endif
// Form 0. Numbered values follow the unmasked DXIL listing.
// Build with -Gis and restore explicit FMad contraction as in build_gbuffer.py.
#include "gbuffer_words.hlsli"

cbuffer CB0 : register(b0, space0) { uint4 root[5]; };
cbuffer CB129 : register(b129, space1) { uint4 cb129[4096]; };
cbuffer CB128 : register(b128, space1) { uint4 cb128[4096]; };
SamplerComparisonState smp0 : register(s0, space0);
SamplerState smp1 : register(s1, space0);
ByteAddressBuffer t1_132 : register(t132, space1);
ByteAddressBuffer descriptors : register(t252, space1);
ByteAddressBuffer t1_131 : register(t131, space1);
ByteAddressBuffer t1_129 : register(t129, space1);
ByteAddressBuffer t1_130 : register(t130, space1);
ByteAddressBuffer t1_128 : register(t128, space1);
ByteAddressBuffer materials : register(t0, space2);
Texture2D<float4> t2_7 : register(t7, space2);
Texture2D<float4> t2_6 : register(t6, space2);
Texture2DArray<float4> detailNoise : register(t5, space2);
Texture2D<float4> t2_4 : register(t4, space2);
ByteAddressBuffer volumeLists : register(t2, space2);
ByteAddressBuffer volumes : register(t1, space2);
ByteAddressBuffer t2_3 : register(t3, space2);

// The 84-byte stride and view offset are dword aligned. At the upper
// clamp shift a vector ending at the limit, repeating its last word.
// A row crossing uint wrap instead continues from the start of the view.
uint4 boundaryWords(uint base, uint offset)
{
    uint limit = 0x7fffffc0u - base;
    uint4 row = volumes.Load4(base + min(offset, limit - 12u));
    if (offset > 0xfffffff3u) {
        uint3 head = volumes.Load3(base);
        uint4 split = select(offset == 0xfffffff8u, uint4(row.ww, head.xy), uint4(row.www, head.x));
        return select(offset == 0xfffffffcu, uint4(row.w, head), split);
    }
    uint4 tail = select(offset == limit - 8u, row.yzww, row);
    tail = select(offset == limit - 4u, row.zwww, tail);
    return select(offset >= limit, row.wwww, tail);
}

struct Input {
    float4 pos : SV_Position;
    float4 color1 : COLOR1;
    float2 t0 : TEXCOORD0;
    float t9 : TEXCOORD9;
    float3 t1 : TEXCOORD1;
    float4 t4 : TEXCOORD4;
    float3 t3 : TEXCOORD3;
    float4 color2 : COLOR2;
    float4 t10 : TEXCOORD10;
    nointerpolation float4 t17 : TEXCOORD17;
};

struct Output {
    float4 rt0 : SV_Target0;
    float4 rt1 : SV_Target1;
    float4 rt2 : SV_Target2;
    float4 rt3 : SV_Target3;
    float2 rt4 : SV_Target4;
};

Output main(Input input)
{
    Output result;
#ifdef QUAD_MASK
    uint rootOffset = root[4].z;
    uint4 draw = root[4u + rootOffset];
    uint lane = (uint(input.pos.x) & 1u) | ((uint(input.pos.y) & 1u) << 1u);
    if (((draw.y >> lane) & 1u) == 0u) discard;
    uint viewBits = draw.w;
#else
    uint rootOffset = root[4].y;
    uint viewBits = root[4u + rootOffset].z;
#endif
    uint4 tables = root[2u + rootOffset];
    uint4 material = root[3u + rootOffset];
    uint v16 = viewBits >> 28u;
    uint materialBase = v16 & 12u;
    uint v18 = 0x7fffffc0u - materialBase;
    // Each pair has adjacent words in the material table. At the
    // address limit, retain the independent clamps and unsigned wrap.
    uint2 surface = read2(materials, materialBase, material.z);
    uint2 layers = read2(materials, materialBase, material.z + 16u);
    uint v41 = viewBits >> 6u;
    uint instanceIndex = t1_132.Load((20u + (v41 & 12u)));
    float v48 = input.t1.y;
    float v49 = input.t4.z;
    float v52 = input.t1.z;
    float v53 = input.t4.y;
    float v55 = input.t4.w;
    float v56 = (mad(v52, v53, (-(v48 * v49)))) * v55;
    uint v63 = descriptors.Load((((tables.x >> 5u) << 2u) + 356u));
    ByteAddressBuffer v70 = ResourceDescriptorHeap[buf(v63).slot];
    uint v71 = viewBits >> 4u;
    uint v72 = v71 & 12u;
    float3 v76 = t1_131.Load<float3>((16u + v72));
    float3 v81 = t1_131.Load<float3>((28u + v72));
    float3 v86 = t1_131.Load<float3>((40u + v72));
    float4 v91 = t1_131.Load<float4>((68u + v72));
    uint v98 = 12u + rootOffset;
    float4 v99 = asfloat(cb129[v98]);
    float v102 = (input.t3.z) - v99.z;
    float pixelY = input.pos.y;
    float v106 = mad((-(pixelY + pixelY)), v91.w, 1.0f);
    float pixelX = input.pos.x;
    float v109 = mad((pixelX + pixelX), v91.z, -1.0f);
    float v113 = mad(v86.x, v109, mad(v106, v86.y, v86.z));
    uint v114 = viewBits & 12u;
    float2 v118 = t1_129.Load<float2>((532u + v114));
    float v121 = mad(v76.x, v109, mad(v106, v76.y, v76.z));
    float v122 = mad(v81.x, v109, mad(v106, v81.y, v81.z));
    bool v127 = (asuint(v118.x) & 1u) == 0u;
    float v130 = (input.t3.x) - v99.x;
    float v133 = (input.t3.y) - v99.y;
    float v134 = input.t1.x;
    float v137 = input.t4.x;
    float v139 = (mad(v48, v137, (-(v134 * v53)))) * v55;
    float v143 = (mad(v134, v49, (-(v52 * v137)))) * v55;
    float texU = input.t0.x;
    float texV = input.t0.y;
    float v233;
    if (v127) {
        uint v211 = viewBits & 12u;
        float3 v213 = t1_129.Load<float3>((160u + v211));
        float3 v218 = t1_129.Load<float3>((148u + v211));
        float v224 = mad(v218.y, v133, v213.y);
        float v225 = saturate(mad(v218.z, v102, v213.z));
        float4 v230 = t2_7.SampleCmpLevelZero(smp0, float2(mad(v218.x, v130, v213.x), v224), v225).xxxx;
        v233 = v230.x;
    } else {
        uint v147 = viewBits & 12u;
        float3 v149 = t1_129.Load<float3>((172u + v147));
        float3 v154 = t1_129.Load<float3>((184u + v147));
        uint2 v159 = t1_129.Load2((468u + v147));
        uint v163 = t1_129.Load((504u + v147));
        float4 v172 = t2_6.Sample(smp1, float2(mad(v149.x, v130, v154.x), mad(v149.y, v133, v154.y)));
        float v175 = f16tof32((v159.y >> 16u));
        float v178 = 1.0f / (f16tof32(v159.y) - v175);
        uint v180 = asuint(v178);
        float v183 = f16tof32(v163);
        float v186 = 1.0f / (f16tof32(v159.x) - v183);
        uint v188 = asuint(v186);
        float v193 = ((saturate(mad(v149.z, v102, v154.z))) - v172.x) - v175;
        float v197 = select((v193 == 0.0f), 0.0f, ((asfloat((select(isinf(v178), (2147483647u & v180), v180)))) * v193));
        float v204 = (exp2(((asfloat(0xbfb8aa3bu) * saturate(v197)) * (f16tof32((v159.x >> 16u)))))) - v183;
        float v208 = select((v204 == 0.0f), 0.0f, ((asfloat((select(isinf(v186), (2147483647u & v188), v188)))) * v204));
        v233 = saturate(v208);
    }
    Texture2D<float4> v237 = ResourceDescriptorHeap[textureSlot(surface.y)];
    SamplerState v239 = SamplerDescriptorHeap[67u];
    float4 v240 = v237.Sample(v239, float2(texU, texV));
    uint v246 = 6u + rootOffset;
    uint v249 = 9u + rootOffset;
    float4 v250 = asfloat(cb128[v249]);
    float v254 = (asfloat(cb128[v246]).x) + (saturate((-v250.z)));
    float v259 = rsqrt((max((mad(v49, v49, (mad(v137, v137, (v53 * v53))))), asfloat(0x00800000u))));
    float v260 = v259 * v49;
    float v264 = max((mad(v139, v139, (mad(v56, v56, (v143 * v143))))), asfloat(0x00800000u));
    float v265 = rsqrt(v264);
    float v266 = v265 * v143;
    Texture2D<float4> v270 = ResourceDescriptorHeap[textureSlot(layers.x)];
    float4 v271 = v270.Sample(v239, float2(texU, texV));
    Texture2D<float4> v277 = ResourceDescriptorHeap[textureSlot(surface.x)];
    SamplerState v279 = SamplerDescriptorHeap[82u];
    float4 v280 = v277.Sample(v279, float2(texU, texV));
    uint v284 = 14u + rootOffset;
    uint4 v285 = cb128[v284];
    bool v287 = v285.w == 0u;
    float v288 = v265 * v139;
    float v289 = v265 * v56;
    float v290 = v259 * v53;
    float v291 = v259 * v137;
    float v293 = mad(v134, v134, (v48 * v48));
    float v312, v313;
    if (v287) {
        v312 = texV;
        v313 = texU;
    } else {
        float v295 = asfloat(v285.w);
        float v299 = mad(asfloat(0x3b360b60u), v295, (-(trunc((asfloat(0x3b360b60u) * v295)))));
        float v302 = (v299 - round(v299)) * asfloat(0x40c90fdbu);
        float v303 = sin(v302);
        float v305 = cos(v302);
        v312 = (mad(v305, texV, (v303 * texU)));
        v313 = (mad(v305, texU, (-(v303 * texV))));
    }
    uint v314 = 13u + rootOffset;
    float4 v315 = asfloat(cb128[v314]);
    bool skipDetail = (24.0f == v315.w) & (24.0f == v315.z);
    SamplerState v322 = SamplerDescriptorHeap[75u];
    SamplerState v324 = SamplerDescriptorHeap[66u];
    float v467, v468, v469;
    if (skipDetail) {
        v467 = 0.0f;
        v468 = 0.0f;
        v469 = 0.5f;
    } else {
        float v328 = asfloat(v285.x);
        float v331 = input.t9;
        float v332 = v315.z * v331;
        float v333 = v315.w * v331;
        bool v335 = asfloat(v285.y) >= 0.0f;
        float v337 = mad((select((v328 < 0.0f), 0.0f, 1.0f)), (v328 - v240.x), v240.x);
        uint v358;
        if (v335) {
            v358 = v285.y;
        } else {
            uint v341 = (uint((16.0f * v240.y))) << 1u;
            uint v342 = 17u + rootOffset;
            uint4 v343 = cb128[v342];
            uint v353 = ((((v343.y >> v341) & 3u) << 2u) | ((v343.x >> v341) & 3u)) | (((v343.z >> v341) & 3u) << 4u);
            v358 = (asuint(float(v353)));
        }
        uint v362 = materials.Load(((min((material.z + 12u), v18)) + materialBase));
        float v364 = v333 * v312;
        float v365 = v332 * v313;
        Texture2DArray<float4> v369 = ResourceDescriptorHeap[textureSlot(v362)];
        float v370 = asfloat(v358);
        float v372 = round(trunc(v370));
        float v374 = asfloat(v285.z);
        // Jitter changes the sample location while preserving the original UV gradients.
        float3 detail = arrayDetail(v369, v322, detailNoise, v324, float2(v365, v364), v372, v374);
        float v460 = v315.y * v337;
        v467 = (v460 * mad(detail.y, 2.0f, -1.0f));
        v468 = (v460 * mad(detail.x, 2.0f, -1.0f));
        v469 = (mad((-0.5f + detail.z), v337, 0.5f));
    }
    uint v470 = 7u + rootOffset;
    float v472 = asfloat(cb128[v470]).y;
    bool v475 = (v472 < 1.0f) | (v472 > 1.0f);
    uint v476 = 15u + rootOffset;
    float4 v477 = asfloat(cb128[v476]);
    float v479 = saturate(v469);
    float v481 = mad(mad(v479, 2.0f, -1.0f), v477.x, 1.0f);
    Texture2D<float4> v485 = ResourceDescriptorHeap[textureSlot(layers.y)];
    float4 v486 = v485.Sample(v322, float2(texU, texV));
    float v490 = v240.z + v240.z;
    float v491 = mad(v490, v469, (-v240.z));
    float v495 = mad((-v490), v469, 1.0f);
    float v496 = 1.0f - v469;
    float v499 = mad(v469, -2.0f, 1.0f);
    float v503 = mad(v469, 2.0f, -1.0f);
    float v506 = mad((0.5f * saturate(v503)), v477.z, (mad(v477.y, saturate(v499), v271.y)));
    float v509 = mad((mad((mad((1.0f - v240.z), -2.0f, -0.0f)), v496, v495)), (select((0.5f > v240.z), 0.0f, 1.0f)), v491);
    float v510 = v481 * v280.y;
    uint v511 = 16u + rootOffset;
    float v514 = (asfloat(cb128[v511]).z) * v509;
    float v515 = mad(v486.y, 2.0f, -1.0f);
    float v516 = v515 * v467;
    float v518 = -v468;
    float v519 = mad(v486.x, 2.0f, -1.0f);
    float v522 = ((mad(v519, v518, (-v516))) + 2.0f) * 0.5f;
    float v523 = mad(v522, v515, v467);
    float v524 = mad(v522, v519, v468);
    float v530 = sqrt((max(asfloat(0x38d1b717u), (mad((-v524), v524, (mad((-v523), v523, 1.0f)))))));
    float v533 = rsqrt((max(mad(v52, v52, v293), asfloat(0x00800000u))));
    float v537 = select(v475, (v472 * v523), v523);
    float v546 = select(v475, (v472 * v524), v524);
    float v547 = mad(v290, v546, (mad(v266, v537, ((v533 * v48) * v530))));
    float v548 = mad(v291, v546, (mad(v289, v537, ((v533 * v134) * v530))));
    float v549 = mad(v260, v546, (mad(v288, v537, ((v533 * v52) * v530))));
    float v553 = max((mad(v549, v549, (mad(v548, v548, (v547 * v547))))), asfloat(0x00800000u));
    float v554 = rsqrt(v553);
    float v555 = v549 * v554;
    float v556 = v548 * v554;
    float v557 = v547 * v554;
    float v558 = v481 * v280.x;
    float v559 = v481 * v280.z;
    uint v560 = 10u + rootOffset;
    float4 v561 = asfloat(cb128[v560]);
    bool v563 = asfloat(0x3d25aee6u) < v561.x;
    float v573;
    if (v563) {
        float v570 = asfloat(0x4019999au) * (log2((asfloat(0x3f72a76fu) * (asfloat(0x3d6147aeu) + v561.x))));
        v573 = exp2(v570);
    } else {
        v573 = (asfloat(0x3d9e8391u) * v561.x);
    }
    bool v575 = asfloat(0x3d25aee6u) < v561.y;
    float v585;
    if (v575) {
        float v582 = asfloat(0x4019999au) * (log2((asfloat(0x3f72a76fu) * (asfloat(0x3d6147aeu) + v561.y))));
        v585 = exp2(v582);
    } else {
        v585 = (asfloat(0x3d9e8391u) * v561.y);
    }
    bool v587 = asfloat(0x3d25aee6u) < v561.z;
    float v597;
    if (v587) {
        float v594 = asfloat(0x4019999au) * (log2((asfloat(0x3f72a76fu) * (asfloat(0x3d6147aeu) + v561.z))));
        v597 = exp2(v594);
    } else {
        v597 = (asfloat(0x3d9e8391u) * v561.z);
    }
    uint v598 = viewBits >> 2u;
    uint v599 = v598 & 12u;
    float4 v603 = t1_130.Load<float4>((312u + v599));
    uint v608 = viewBits & 12u;
    float v610 = t1_129.Load<float>((232u + v608));
    float v612 = input.pos.w;
    float v613 = v122 * v612;
    float v615 = mad(v118.y, (v613 - v99.y), 0.5f);
    uint v617 = t1_129.Load((504u + v608));
    uint v620 = t1_129.Load((548u + v608));
    uint v622 = viewBits >> 6u;
    float v624 = t1_132.Load<float>((v622 & 12u));
    float v626 = saturate(v506);
    uint v628 = 5u + rootOffset;
    float4 v629 = asfloat(cb128[v628]);
    float v633 = v121 * v612;
    float4 v638 = t2_4.SampleLevel(v324, float2((mad(v118.y, (v633 - v99.x), 0.5f)), v615), 0.0f);
    float v642 = v612 - v603.x;
    float v646 = v113 * v612;
    float v649 = -(rsqrt((mad(v646, v646, (mad(v633, v633, (v613 * v613)))))));
    float v651 = select((v613 == 0.0f), 0.0f, (v613 * v649));
    float v654 = select((v633 == 0.0f), 0.0f, (v633 * v649));
    float v657 = select((v646 == 0.0f), 0.0f, (v646 * v649));
    uint v658 = 4u + rootOffset;
    float v661 = (asfloat(cb128[v658]).w) * ((asfloat(0xbefcfcfdu) + v240.z) + v514);
    float v663 = 1.0f / (v603.y - v603.x);
    uint v665 = asuint(v663);
    float v668 = f16tof32(v620);
    float v675 = (max(min(v638.x, v668), (min(max(v638.x, v668), (f16tof32((v620 >> 16u))))))) * v233;
    float v682 = asfloat(0x3f010101u) - (f16tof32((v617 >> 16u)));
    float v685 = input.color1.y;
    float v686 = v585 - v685;
    float v688 = input.color1.x;
    float v689 = v573 - v688;
    float v691 = v510 * mad(v250.w, v686, v685);
    float v692 = input.color1.z;
    float v693 = v597 - v692;
    float v695 = v558 * mad(v250.w, v689, v688);
    float v696 = v559 * mad(v250.w, v693, v692);
    float v698 = select((v624 <= 0.0f), ((v675 * (saturate((asfloat(0x3fc4ec4fu) * (v52 - v610))))) * v682), 0.0f);
    float v703 = mad((-(saturate(mad(-10.0f, v698, 1.0f)))), v629.y, v698);
    uint v704 = 2u + rootOffset;
    float4 v705 = asfloat(cb128[v704]);
    float v708 = v705.x * (input.color2.w);
    float v712 = select((v642 == 0.0f), 0.0f, ((asfloat((select(isinf(v663), (2147483647u & v665), v665)))) * v642));
    float v715 = mad(asfloat(0x3e59999au), v695, (asfloat(0x3f372474u) * v691));
    float v717 = v705.y * (mad(asfloat(0x3d93a92au), v696, v715));
    float v731 = saturate((1.0f - (mad(v555, v657, (mad(v556, v654, mad(v557, v651, -0.0f)))))));
    float v732 = v731 * v731;
    float v733 = v732 * v732;
    float v736 = mad((mad(v717, (input.color2.x), (-v695))), v708, v695);
    float v737 = mad((mad(v717, (input.color2.y), (-v691))), v708, v691);
    float v738 = mad((mad(v717, (input.color2.z), (-v696))), v708, v696);
    float v739 = ((v733 * v733) * v732) * (mad((v629.z + 1.0f), v626, (-v626)));
    float v742 = 1.0f - (sqrt(abs(v603.z)));
    bool v743 = v603.z > 0.0f;
    float v748;
    if (v743) {
        v748 = (1.0f / v742);
    } else {
        v748 = v742;
    }
    float v749 = saturate(v712);
    float v751 = (v603.w - v749) * v748;
    float v752 = v603.w * v749;
    float v764 = mad(((1.0f - v603.w) * (-1.0f + v749)), (1.0f / ((asfloat(0x3f800008u) - v749) - v751)), 1.0f);
    float v766 = select((v603.w > v749), (select((v752 == 0.0f), 0.0f, (v752 * (1.0f / (v751 + v749))))), v764);
    float2 v768 = t1_130.Load<float2>((v599 + 304u));
    uint v771 = t1_130.Load((1520u + v599));
    float v776 = v629.x + v661;
    float v778 = mad(v52, v657, (mad(v134, v654, (v48 * v651))));
    float v781 = float(((v771 + 19u) & 63u));
    float v783 = asfloat(0x3bbf4590u) * (mad(asfloat(0x40b2d2d8u), v781, pixelY));
    float v784 = mad(asfloat(0x40b2d2d8u), v781, pixelX);
    float v785 = mad(asfloat(0x3d897143u), v784, v783);
    float v786 = frac(v785);
    float v789 = input.t10.x;
    float v792 = 1.0f / (input.t10.w);
    float v794 = select((v789 == 0.0f), 0.0f, (v789 * v792));
    float v795 = input.t10.y;
    float v798 = select((v795 == 0.0f), 0.0f, (v795 * v792));
    float v800 = frac((asfloat(0x4253ee82u) * (select((v786 >= 1.0f), asfloat(0x3f7fffffu), v786))));
    float v802 = select((v800 >= 1.0f), asfloat(0x3f7fffffu), v800);
    float v804 = saturate(v766);
    float v806 = v739 + v626;
    uint v807 = 8u + rootOffset;
    float v809 = asfloat(cb128[v807]).y;
    bool v810 = v809 <= 0.0f;
    float v811 = saturate(v254);
    float v812 = v811 + v811;
    float v813 = (mad((v768.y - v768.x), v804, v768.x)) * v776;
    float roughness;
    if (v810) {
        roughness = v806;
    } else {
        // The original gradients are lane 1 - 0 and lane 2 - 0.
        float3 normal = float3(v557, v556, v555);
        float3 dx = ddx_coarse(normal);
        float3 dy = ddy_coarse(normal);
        float v829 = t1_130.Load<float>(1568u + v599);
        float v850 = mad(dx.z, dx.z, mad(dx.y, dx.y, dx.x * dx.x));
        float v853 = (v809 * asfloat(0x3e22f983u)) * ((mad(dy.z, dy.z, mad(dy.y, dy.y, dy.x * dy.x))) + v850);
        float v854 = v829 + 1.0f;
        roughness = (saturate(((sqrt((min(asfloat(0x3e3851ecu), (v853 * v854))))) + v806)));
    }
    float2 v875 = t1_130.Load<float2>((1728u + v599));
    uint v878 = viewBits & 3u;
    uint v883 = t1_128.Load((40u + (v878 << 2u)));
    float v890 = (v794 - pixelX) + (v91.x * 0.5f);
    float v896 = (v798 - pixelY) + (v91.y * 0.5f);
    float v901 = v813 * (1.0f / ((asfloat(0x40384a12u) * (max(asfloat(0x3e31ceafu), v778))) * v768.y));
    float v902 = select((v813 == 0.0f), 0.0f, v901);
    float v905 = (max(max(v736, v737), v738)) - v875.x;
    float v907 = 1.0f / ((abs(v557) + abs(v556)) + abs(v555));
    uint v915 = asuint((saturate((select((v555 == 0.0f), 0.0f, (v555 * (-v907)))))));
    uint v916 = v915 ^ 0x80000000u;
    float v920 = mad(v556, v907, (asfloat((select((0.0f <= (select((v556 == 0.0f), 0.0f, (v556 * v907)))), v915, v916)))));
    float v922 = 1.0f / (v875.y - v875.x);
    uint v923 = asuint(v922);
    float v933 = select((v905 == 0.0f), 0.0f, ((asfloat((select(isinf(v922), (2147483647u & v923), v923)))) * v905));
    float v937 = mad(v557, v907, (asfloat((select((0.0f <= (select((v557 == 0.0f), 0.0f, (v557 * v907)))), v915, v916)))));
    float v939 = -saturate(v933);
    float v942 = saturate((mad(v629.w, asfloat(0x3d23d70au), asfloat(0x3d23d70au))));
    float v943 = mad(v939, v942, 1.0f);
    float v954 = asfloat(((0x80000000u & asuint(v902)) | (2147483647u & (asuint((sqrt(abs(v902))))))));
    float v957 = mad(v802, asfloat(0x3c008081u), asfloat(0xbb808081u));
    float v958 = (saturate(mad(v954, 0.5f, 0.5f))) + v957;
    float v959 = sqrt((mad((-mad(v939, v942, v738)), v271.x, v943)));
    float v960 = 1.0f - v959;
    bool v962 = (v883 & 1u) == 0u;
    float v963 = mad(2047.5f, v937, 2047.5f);
    float v966 = v957 + (min(max(v703, -1.0f), 1.0f));
    float v969 = mad(v271.x, (-mad(v939, v942, v736)), v943);
    float v972 = mad(v271.x, (-mad(v939, v942, v737)), v943);
    float v974 = saturate((1.0f - v271.x));
    float v975 = v974 * v738;
    float v976 = v974 * v736;
    float v977 = v974 * v737;
    float v978 = mad(2047.5f, v920, 2047.5f);

    // Search at most 128 volumes. An empty list or a miss leaves full coverage.
    uint v1542;
    if (v962) {
        v1542 = 1065353216u;
    } else {
        uint v983 = buf(v63).base;
        uint v989 = v70.Load(((min(((instanceIndex * 48u) + 36u), (0x7fffffc0u - v983))) + v983));
        uint v991 = viewBits >> 24u;
        uint v994 = (v989 & 65535u) * 76u;
        uint v999 = volumeLists.Load(((v994 + 72u) + (v991 & 12u)));
        bool v1002 = (v999 & 16u) != 0u;
        if (v1002) {
            v1542 = 1065353216u;
        } else {
            uint v1004 = v991 & 12u;
            uint volumeCount = volumeLists.Load((v994 + v1004));
            uint v1424, v1425, v1426, v1427, v1430, v1431;
            float v1428, v1429;
            bool found = false;
            if (volumeCount != 0u) {
                uint v1010 = viewBits >> 26u;
                uint volumeBase = v1010 & 12u;
                uint v1013 = 32u + (v878 << 2u);
                float searchRadius = max(t1_128.Load<float>(v1013), 0.0f);
                uint volumeIndex = 0u;
                [loop] while (true) {
                    uint v1019 = volumeIndex << 2u;
                    uint v1024 = volumeLists.Load(((min((v994 + (v1019 + 4u)), (0x7fffffc0u - v1004))) + v1004));
                    // Five full vectors include both the mask offset and packed dimensions.
                    uint offset = v1024 * 84u;
                    uint4 a, b, c, d, e;
                    [branch] if (offset <= 0x7fffffc0u - volumeBase - 76u) {
                        uint address = volumeBase + offset;
                        a = volumes.Load4(address);
                        b = volumes.Load4(address + 16u);
                        c = volumes.Load4(address + 32u);
                        d = volumes.Load4(address + 48u);
                        e = volumes.Load4(address + 64u);
                    } else {
                        a = boundaryWords(volumeBase, offset);
                        b = boundaryWords(volumeBase, offset + 16u);
                        c = boundaryWords(volumeBase, offset + 32u);
                        d = boundaryWords(volumeBase, offset + 48u);
                        e = boundaryWords(volumeBase, offset + 64u);
                    }
                    uint maskOffset = a.x;
                    uint packedDimensions = d.y;
                    float4 rowX = asfloat(uint4(a.yzw, b.x));
                    float4 rowY = asfloat(uint4(b.yzw, c.x));
                    float4 rowZ = asfloat(uint4(c.yzw, d.x));
                    float3 boxMin = asfloat(uint3(d.zw, e.x));
                    float3 boxMax = asfloat(e.yzw);
                    float v1173 = v130 - rowX.w;
                    float v1174 = rowX.z * v1173;
                    float v1175 = boxMax.y - boxMin.y;
                    uint v1177 = (packedDimensions >> 10u) & 0x3ffu;
                    float v1178 = float(v1177);
                    float v1181 = select((v1175 == 0.0f), 0.0f, (v1175 * (1.0f / v1178)));
                    float v1182 = boxMax.x - boxMin.x;
                    uint v1184 = packedDimensions & 1023u;
                    float v1185 = float(v1184);
                    float v1188 = select((v1182 == 0.0f), 0.0f, (v1182 * (1.0f / v1185)));
                    float v1189 = v133 - rowY.w;
                    float v1190 = rowX.y * v1173;
                    float v1191 = mad(rowY.y, v1189, v1190);
                    float v1192 = rowX.x * v1173;
                    float v1193 = mad(rowY.x, v1189, v1192);
                    float v1194 = mad(rowY.z, v1189, v1174);
                    float v1195 = boxMax.z - boxMin.z;
                    uint v1197 = (packedDimensions >> 20u) & 0x3ffu;
                    float v1198 = float(v1197);
                    float v1201 = select((v1195 == 0.0f), 0.0f, (v1195 * (1.0f / v1198)));
                    float v1207 = v102 - rowZ.w;
                    float v1208 = mad(rowZ.y, v1207, v1191);
                    float v1209 = mad(rowZ.x, v1207, v1193);
                    uint v1210 = asuint(v1181);
                    uint v1214 = asuint((1.0f / v1181));
                    uint v1221 = (v1210 & 8388607u) | 8388608u;
                    float v1224 = ((asfloat((v1214 & 2147483647u))) * (asfloat((v1210 & 2139095040u)))) * asfloat(0x34000000u);
                    uint v1227 = uint(int((round(((float(int((v1221 * ((v1214 & 8388607u) | 8388608u))))) * v1224)))));
                    uint v1228 = v1214 - v1227;
                    uint v1232 = (v1221 * ((v1228 & 8388607u) | 8388608u)) << 1u;
                    uint v1239 = (v1228 - (select((int(v1232) > int(v1221)), 1u, 0u))) + (select((int(v1232) < int((0u - v1221))), 1u, 0u));
                    float v1244 = mad(rowZ.z, v1207, v1194);
                    float v1245 = v1208 - boxMin.y;
                    float v1246 = v1209 - boxMin.x;
                    uint v1247 = asuint(v1188);
                    uint v1251 = asuint((1.0f / v1188));
                    uint v1258 = (v1247 & 8388607u) | 8388608u;
                    float v1261 = ((asfloat((v1251 & 2147483647u))) * (asfloat((v1247 & 2139095040u)))) * asfloat(0x34000000u);
                    uint v1264 = uint(int((round(((float(int((v1258 * ((v1251 & 8388607u) | 8388608u))))) * v1261)))));
                    uint v1265 = v1251 - v1264;
                    uint v1269 = (v1258 * ((v1265 & 8388607u) | 8388608u)) << 1u;
                    uint v1276 = (v1265 - (select((int(v1269) > int(v1258)), 1u, 0u))) + (select((int(v1269) < int((0u - v1258))), 1u, 0u));
                    float v1281 = v1244 - boxMin.z;
                    uint v1282 = asuint(v1201);
                    uint v1286 = asuint((1.0f / v1201));
                    uint v1293 = (v1282 & 8388607u) | 8388608u;
                    float v1296 = ((asfloat((v1286 & 2147483647u))) * (asfloat((v1282 & 2139095040u)))) * asfloat(0x34000000u);
                    uint v1299 = uint(int((round(((float(int((v1293 * ((v1286 & 8388607u) | 8388608u))))) * v1296)))));
                    uint v1300 = v1286 - v1299;
                    uint v1304 = (v1293 * ((v1300 & 8388607u) | 8388608u)) << 1u;
                    uint v1311 = (v1300 - (select((int(v1304) > int(v1293)), 1u, 0u))) + (select((int(v1304) < int((0u - v1293))), 1u, 0u));
                    float v1318 = v1245 * (asfloat((select(((((v1210 >> 23u) & 0xffu) - 1u) <= 250u), v1239, v1214))));
                    float v1319 = select((v1245 == 0.0f), 0.0f, v1318);
                    float v1322 = v1246 * (asfloat((select(((((v1247 >> 23u) & 0xffu) - 1u) <= 250u), v1276, v1251))));
                    float v1323 = select((v1246 == 0.0f), 0.0f, v1322);
                    float v1326 = v1281 * (asfloat((select(((((v1282 >> 23u) & 0xffu) - 1u) <= 250u), v1311, v1286))));
                    float v1327 = select((v1281 == 0.0f), 0.0f, v1326);
                    bool v1332 = (0.0f <= v1327) & ((0.0f <= v1323) & (0.0f <= v1319));
                    bool inside = v1332 & (v1327 < v1198) & (v1319 < v1178) & (v1323 < v1185);
                    float signedDistance;
                    if (!inside) {
                        float v1381 = (v1323 - (max(min(v1323, 0.0f), (min(max(v1323, 0.0f), v1185))))) * v1188;
                        float v1383 = (v1319 - (max(min(v1319, 0.0f), (min(max(v1319, 0.0f), v1178))))) * v1181;
                        float v1385 = (v1327 - (max(min(v1327, 0.0f), (min(max(v1327, 0.0f), v1198))))) * v1201;
                        signedDistance = (sqrt((mad(v1385, v1385, (mad(v1383, v1383, (v1381 * v1381)))))));
                    } else {
                        float nearest = min(min(v1185 - v1323, v1323) * v1188, min(v1178 - v1319, v1319) * v1181);
                        signedDistance = 0.0f - min(nearest, min(v1198 - v1327, v1327) * v1201);
                    }
                    bool v1395 = signedDistance <= searchRadius;
                    bool v1397 = v1395 & (maskOffset != 0xffffffffu);
                    if (v1397) {
                        v1424 = v1197;
                        v1425 = v1177;
                        v1426 = maskOffset;
                        v1427 = v1184;
                        v1428 = signedDistance;
                        v1429 = v1327;
                        v1430 = asuint(v1323);
                        v1431 = asuint(v1319);
                        found = true;
                        break;
                    }
                    ++volumeIndex;
                    if (volumeIndex >= min(volumeCount, 128u)) break;
                }
            }
            uint v1538;
            if (!found) {
                v1538 = 1065353216u;
            } else {
                float v1435 = asfloat(v1430);
                float v1437 = asfloat(v1431);
                float v1439 = floor(v1429);
                uint v1440 = uint(int(floor(v1435)));
                uint v1441 = uint(int(floor(v1437)));
                uint v1442 = uint(int(v1439));
                bool v1443 = 0.0f >= v1428;
                if (v1443) {
                    uint v1446 = viewBits & 3u;
                    float v1449 = t1_128.Load<float>((12u + (v1446 << 2u)));
                    float v1451 = 0.5f - v1429;
                    float v1452 = 0.5f - v1435;
                    float v1453 = 0.5f - v1437;
                    bool v1454 = v1449 == 0.0f;
                    uint v1455 = viewBits >> 28u;
                    uint v1456 = v1455 & 12u;
                    uint v1458 = 0xffffffffu;
                    float v1459 = 0.0f;
                    float v1460 = 0.0f;
                    float v1520, v1521;
                    [loop] while (true) {
                        uint v1461 = v1458 + v1440;
                        bool v1463 = v1461 < v1427;
                        float v1464 = v1452 + (float(int(v1461)));
                        float v1465 = v1464 * v1464;
                        uint v1467 = 0xffffffffu;
                        float v1468 = v1459;
                        float v1469 = v1460;
                        [loop] while (true) {
                            uint v1470 = v1467 + v1441;
                            bool v1472 = v1470 < v1425;
                            uint v1473 = v1470 | v1461;
                            float v1474 = v1453 + (float(int(v1470)));
                            float v1475 = mad(v1474, v1474, v1465);
                            bool v1476 = v1472 & v1463;
                            uint v1478 = 0xffffffffu;
                            float v1479 = v1468;
                            float v1480 = v1469;
                            [loop] while (true) {
                                uint v1481 = v1478 + v1442;
                                bool v1482 = v1481 < v1424;
                                bool v1487 = !((-1 < int((v1473 | v1481))) & (v1482 & v1476));
                                float v1489 = v1451 + (float(int(v1481)));
                                float v1494 = saturate((asfloat(0xbf2aaaabu) * (-1.5f + (sqrt(mad(v1489, v1489, v1475))))));
                                float v1498 = exp2((select(v1454, 0.0f, (v1449 * log2(v1494)))));
                                if (v1487) {
                                    v1520 = v1480;
                                } else {
                                    uint v1501 = v1481 * v1425;
                                    uint v1503 = (v1501 + v1470) * v1427;
                                    uint v1504 = v1503 + v1461;
                                    uint v1507 = (536870908u & (v1504 >> 3u)) + v1426;
                                    uint v1510 = materials.Load(((min(v1507, (0x7fffffc0u - v1456))) + v1456));
                                    float v1516 = v1498 + v1480;
                                    float v1517 = select((0u != (v1510 & (1u << (v1504 & 31u)))), v1516, v1480);
                                    v1520 = v1517;
                                }
                                v1521 = v1498 + v1479;
                                uint v1522 = v1478 + 1u;
                                bool v1523 = v1522 == 2u;
                                if (v1523) {
                                    break;
                                } else {
                                    v1478 = v1522;
                                    v1479 = v1521;
                                    v1480 = v1520;
                                    continue;
                                }
                            }
                            uint v1525 = v1467 + 1u;
                            bool v1526 = v1525 == 2u;
                            if (v1526) {
                                break;
                            } else {
                                v1467 = v1525;
                                v1468 = v1521;
                                v1469 = v1520;
                                continue;
                            }
                        }
                        uint v1528 = v1458 + 1u;
                        bool v1529 = v1528 == 2u;
                        if (v1529) {
                            break;
                        } else {
                            v1458 = v1528;
                            v1459 = v1521;
                            v1460 = v1520;
                            continue;
                        }
                    }
                    float v1532 = -v1520;
                    v1538 = (asuint((mad(v1532, (1.0f / v1521), 1.0f))));
                } else {
                    v1538 = 1065353216u;
                }
            }
            v1542 = v1538;
        }
    }

    float coverage = asfloat(v1542);
    float v1544 = input.t17.x;
    uint v1546 = viewBits >> 22u;
    uint v1551 = t2_3.Load((32u + (v1546 & 12u)));
    float v1555 = float(((v771 + 9u) & 63u));
    float v1558 = asfloat(0x3bbf4590u) * (mad(asfloat(0x40b2d2d8u), v1555, pixelY));
    float v1560 = frac((mad(asfloat(0x3d897143u), (mad(asfloat(0x40b2d2d8u), v1555, pixelX)), v1558)));
    float v1564 = frac((asfloat(0x4253ee82u) * (select((v1560 >= 1.0f), asfloat(0x3f7fffffu), v1560))));
    float threshold = select((v1551 != 0u), (mad((-coverage), v1544, 1.0f)), (coverage * v1544));
    bool rejectPixel = (select((v1564 >= 1.0f), asfloat(0x3f7fffffu), v1564)) > threshold;
    // Only helper lanes and discarded pixels skipped the final packing.
    // No gradient or side effect follows, so one per-pixel discard suffices.
    if (rejectPixel) discard;
    uint v1585 = uint(v963) << 12u;
    uint v1586 = uint(v978);
    result.rt0.x = v976;
    result.rt0.y = v977;
    result.rt0.z = v975;
    bool v1588 = 0.0f < (v812 + v812);
    float v1589 = select(v1588, asfloat(0x3ca0a0a1u), 0.0f);
    result.rt0.w = v1589;
    float v1590 = 1.0f - roughness;
    result.rt1.x = v1590;
    float v1593 = asfloat(0x3b808081u) * (float((v1586 & 255u)));
    result.rt1.y = v1593;
    uint v1594 = v1585 | v1586;
    float v1597 = asfloat(0x3b808081u) * (float(((v1594 >> 8u) & 0xffu)));
    result.rt1.z = v1597;
    float v1600 = asfloat(0x3b808081u) * (float(((v1594 >> 16u) & 0xffu)));
    result.rt1.w = v1600;
    float v1603 = sqrt((1.0f - sqrt(v969)));
    result.rt2.x = v1603;
    float v1606 = sqrt((1.0f - sqrt(v972)));
    result.rt2.y = v1606;
    float v1607 = sqrt(v960);
    result.rt2.z = v1607;
    float v1608 = select(v1588, v811, 0.5f);
    result.rt2.w = v1608;
    float v1609 = saturate(v958);
    result.rt3.x = v1609;
    float v1610 = saturate(v966);
    result.rt3.y = v1610;
    float v1613 = asfloat(0x3b808081u) * (float((instanceIndex & 255u)));
    result.rt3.z = v1613;
    float v1616 = asfloat(0x3b808081u) * (float(((instanceIndex >> 8u) & 0xffu)));
    result.rt3.w = v1616;
    result.rt4.x = v890;
    result.rt4.y = v896;
    return result;
}
