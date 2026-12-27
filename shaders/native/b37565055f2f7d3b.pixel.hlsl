#ifndef QUAD_MASK
// BINDS: fb0a92199e06a164
#else
// BINDS: 0377ad5483099277
#endif
// Compile main with DXC -T ps_6_6 -HV 2021 -O3 -Gis -WX -Qstrip_reflect.
// Apply build_ada_lighting.restore_mad to the -dumpbin listing to keep
// explicit FMads fusible. Assemble and sign with native/tools/meshes/asm.cpp.
// Glass. Use -DQUAD_MASK=1 for the masked variant.
// In both forms replace the null SV_Barycentrics metadata operand with
// a reference to !{i32 3, i32 6} before assembly. Form 0 marks yz used
// even though there are no barycentric loads.
// Numbered values refer to the form-0 listing. The pixel form supplies the common body.

cbuffer CB0 : register(b0, space0) { float4 cb0[5]; };
cbuffer CB128 : register(b128, space1) { float4 cb128[4096]; };
cbuffer CB130 : register(b130, space1) { float4 cb130[4096]; };
cbuffer CB129 : register(b129, space1) { float4 cb129[4096]; };
SamplerState smp0 : register(s0, space0);
SamplerComparisonState smp1 : register(s1, space0);
SamplerState smp2 : register(s2, space0);
SamplerState smp3 : register(s3, space0);
SamplerState smp4 : register(s4, space0);
SamplerState smp5 : register(s5, space0);
ByteAddressBuffer t1_128 : register(t128, space1);
ByteAddressBuffer t1_130 : register(t130, space1);
ByteAddressBuffer t1_252 : register(t252, space1);
ByteAddressBuffer t1_131 : register(t131, space1);
ByteAddressBuffer t1_129 : register(t129, space1);
ByteAddressBuffer t2_10 : register(t10, space2);
ByteAddressBuffer t2_6 : register(t6, space2);
Texture2D<float4> t2_32 : register(t32, space2);
Texture2D<float4> t2_22 : register(t22, space2);
ByteAddressBuffer t2_2 : register(t2, space2);
Texture2DArray<float4> t2_20 : register(t20, space2);
Texture2D<uint4> t2_19 : register(t19, space2);
Texture2D<float4> t2_33 : register(t33, space2);
Texture2D<float4> t2_41 : register(t41, space2);
Texture2D<float4> t2_27 : register(t27, space2);
Texture2D<float4> t2_37 : register(t37, space2);
Texture2D<float4> t2_31 : register(t31, space2);
Texture2D<float4> t2_25 : register(t25, space2);
Texture2D<float4> t2_40 : register(t40, space2);
Texture2D<float4> t2_23 : register(t23, space2);
Texture2D<float4> t2_18 : register(t18, space2);
ByteAddressBuffer t2_11 : register(t11, space2);
Texture2D<float4> t2_17 : register(t17, space2);
ByteAddressBuffer t2_8 : register(t8, space2);
ByteAddressBuffer t2_7 : register(t7, space2);
Texture2DArray<float4> t2_14 : register(t14, space2);
Texture1D<float4> t2_38 : register(t38, space2);
Texture2D<float4> t2_12 : register(t12, space2);
Buffer<float4> t2_21 : register(t21, space2);
Texture2D<float4> t2_30 : register(t30, space2);
Buffer<float4> t2_16 : register(t16, space2);
ByteAddressBuffer t2_0 : register(t0, space2);
ByteAddressBuffer t2_1 : register(t1, space2);
ByteAddressBuffer t2_3 : register(t3, space2);
ByteAddressBuffer t2_4 : register(t4, space2);
Texture2D<float4> t2_34 : register(t34, space2);
Buffer<float4> t2_15 : register(t15, space2);
ByteAddressBuffer t2_5 : register(t5, space2);
Texture2D<float4> t2_13 : register(t13, space2);
Texture2D<float4> t2_29 : register(t29, space2);
ByteAddressBuffer t2_9 : register(t9, space2);
Texture2D<float4> t2_39 : register(t39, space2);
Texture3D<float4> t2_26 : register(t26, space2);
Texture3D<float4> t2_36 : register(t36, space2);
Texture2D<float4> t2_35 : register(t35, space2);
Texture2D<float4> t2_28 : register(t28, space2);
Texture2D<uint4> t2_24 : register(t24, space2);

struct Varyings
{
    noperspective float4 position : SV_Position;
    float4 color0 : COLOR0;
    float4 color1 : COLOR1;
    float2 uv : TEXCOORD0;
    float4 t1 : TEXCOORD1;
    float4 t4 : TEXCOORD4;
    float4 t3 : TEXCOORD3;
    float3 t21 : TEXCOORD21;
    float3 t14 : TEXCOORD14;
    float3 bary : SV_Barycentrics;
};

struct PixelOutput
{
    float4 target0 : SV_Target0;
    float4 target1 : SV_Target1;
};

uint ubfe(uint width, uint shift, uint value)
{
    return (value >> (shift & 31u)) & ((1u << width) - 1u);
}

// High word of the unsigned product, without requiring 64-bit pixel ALU.
uint mulHigh(uint a, uint b)
{
    uint lo = (a & 65535u) * (b & 65535u);
    uint mid = (a >> 16u) * (b & 65535u) + (lo >> 16u);
    uint carry = (mid & 65535u) + (a & 65535u) * (b >> 16u);
    return (a >> 16u) * (b >> 16u) + (mid >> 16u) + (carry >> 16u);
}

#include "gbuffer_words.hlsli"

#ifndef QUAD_MASK
[earlydepthstencil]
#endif
PixelOutput main(Varyings input)
{
    PixelOutput output = (PixelOutput)0;
    bool v154, v238, v241, v5492, v5493;
    float v231, v376, v377, v516, v517, v518, v529, v530, v531, v806;
    float v810, v812, v1186, v1187, v1188, v1342, v1385, v1387, v1431, v1432;
    float v1433, v1503, v1504, v1505, v1506, v1789, v1805, v1806, v1807, v1808;
    float v1864, v2134, v2135, v2136, v2137, v2192, v2193, v2194, v2313, v2314;
    float v2315, v2316, v2400, v2401, v2402, v2403, v2404, v2405, v2406, v2407;
    float v2408, v2555, v2556, v2557, v2558, v2559, v2560, v2561, v2562, v2563;
    float v2599, v2600, v2601, v2602, v2603, v2604, v2605, v2606, v2607, v2647;
    float v2648, v2649, v2650, v2730, v2761, v2773, v3154, v3166, v3232, v3347;
    float v3348, v3349, v3456, v3457, v3458, v3751, v3752, v3753, v3907, v3908;
    float v3909, v4487, v4488, v4489, v4577, v4578, v4579, v4610, v4611, v4612;
    float v4613, v4614, v4615, v4616, v4617, v4618, v4619, v4620, v4621, v4622;
    float v4623, v4624, v4625, v4626, v4627, v4628, v4629, v4631, v4632, v4633;
    float v4634, v4635, v4636, v4637, v4638, v4639, v4640, v4641, v4642, v4643;
    float v4644, v4645, v4646, v4647, v4648, v4649, v4650, v4826, v4827, v4828;
    float v4911, v4912, v4913, v4963, v4964, v4965, v4966, v4967, v4968, v4969;
    float v4970, v4971, v4972, v4973, v4974, v4975, v4976, v4977, v4978, v4979;
    float v4980, v4981, v4982, v4983, v4984, v4985, v4986, v5040, v5041, v5042;
    float v5057, v5058, v5059, v5101, v5111, v5112, v5113, v5176, v5177, v5178;
    float v5179, v5180, v5181, v5197, v5198, v5199, v5200, v5201, v5202, v5203;
    float v5204, v5205, v5206, v5207, v5208, v5209, v5210, v5211, v5212, v5213;
    float v5261, v5262, v5263, v5264, v5336, v5337, v5338, v5339, v5340, v5341;
    float v5342, v5343, v5344, v5353, v5354, v5355, v5356, v5357, v5358, v5359;
    float v5360, v5361, v5372, v5373, v5374, v5375, v5376, v5377, v5378, v5379;
    float v5380, v5961, v5978, v5979, v5980, v5981, v5982, v5983, v5984, v6233;
    float v6234, v6235, v6236, v6237, v6238, v6239, v6247, v6812, v6820, v6821;
    float v6822, v6823, v6914, v6915, v6917, v6920, v6950, v6951, v6955, v7072;
    float v7073, v7074, v7076, v7077, v7335, v7336, v7337, v7338, v7339, v7340;
    float v7428, v7429, v7430, v7431, v7432, v7433, v7438, v7439, v7440, v7441;
    float v7442, v7443, v2754, v5494, v5497, v5500, v6461, v6464, v6467;
    uint v340, v424, v642, v677, v746, v780, v797, v839, v1088, v1089;
    uint v1090, v1091, v1092, v1093, v1123, v1124, v1125, v1126, v1127, v1128;
    uint v1169, v1170, v1171, v1172, v1173, v1174, v1386, v1616, v1736, v1737;
    uint v1790, v2409, v2554, v2564, v2577, v2597, v2598, v2728, v2729, v2954;
    uint v2955, v5381, v5382, v5482, v5483, v5484, v5485, v5486, v5487, v5488;
    uint v5489, v5490, v5491, v5522, v5659, v5660, v5661, v5662, v5663, v5664;
    uint v5665, v5666, v6012, v6013, v6014, v6015, v6016, v6017, v6018, v6024;
    uint v6025, v6026, v6027, v6028, v6029, v6030, v6456, v6457, v6458, v6459;
    uint v6460, v6600, v6601, v6602, v6603, v6604, v6842, v6843, v6844, v6845;
    uint v6850, v6851, v6852, v6853, v6916, v6918, v6919, v6952, v6953, v6954;
    uint v7007, v7075, v7341, v7342, v7434, v7444, v5504, v5506, v5508, v5523;

#ifdef QUAD_MASK
    uint v4 = asuint(cb0[4].z);
#else
    uint v4 = asuint(cb0[4].y);
#endif
    uint v8 = v4;
    uint4 v10 = asuint(cb0[2u + v8]);
    float v11 = input.position.y;
    float v13 = input.position.x;
    uint v18 = (uint(v13) & 1u) | ((uint(v11) & 1u) << 1u);
    bool v19 = 1u == v18;
    uint4 v23 = asuint(cb0[4u + v8]);
#ifdef QUAD_MASK
    if (((v23.y >> v18) & 1u) == 0u) discard;
    uint v24 = v23.w;
#else
    uint v24 = v23.z;
#endif
    uint v26 = (v24 >> 8u) & 12u;
    float4 v28 = asfloat(t2_10.Load4((16u + v26)));
    float v33 = v19 ? v28.y : v28.x;
    bool v34 = 2u == v18;
    float v35 = v34 ? v28.z : v33;
    bool v36 = 3u == v18;
    bool v38 = 1.0f > (v36 ? v28.w : v35);
    bool v39 = !v38;
    float v67 = input.uv.x;
    float v68 = input.uv.y;
    uint v72 = (asuint(cb0[(3u + v8)])).z;
    uint v77 = t2_10.Load((108u + v26));
    uint v78 = v77;
    uint v79 = v72 + 28u;
    uint v82 = (v24 >> 16u) & 12u;
    uint v83 = 0x7fffffc0u - v82;
    // Two independent word pairs, with the per-component clamp on overflow.
    uint2 material = read2(t2_6, v82, v72);
    uint2 textures = read2(t2_6, v82, v72 + 16u);
    uint v87 = material.x;
    uint v91 = textures.y;
    uint v95 = material.y;
    uint v99 = textures.x;
    uint v102 = t2_6.Load((min(v79, v83) + v82));
    uint v103 = v102;
    float v104 = input.t1.z;
    float v105 = input.t4.x;
    float v106 = v104 * v105;
    float v107 = input.t1.y;
    float v108 = input.t4.z;
    float v110 = input.t1.x;
    float v111 = input.t4.y;
    float v119 = input.t4.w;
    float v120 = (mad(v104, v111, (-(v107 * v108)))) * v119;
    float v121 = (mad(v110, v108, (-v106))) * v119;
    float v122 = (mad(v107, v105, (-(v110 * v111)))) * v119;
    float v124 = input.position.z;
    if (v78 == 0u)
    {
        v154 = v39;
    }
    else
    {
        float4 v132 = t2_32.Load(int3(uint(v13), uint(v11), 0u));
        float v133 = v132.x;
        bool v135 = abs(v133) > 0.0f;
        bool v137 = asfloat((20u + asuint(v124))) >= v133;
        bool v138 = v137 && v135;
        v154 = (!(v138 || v38));
    }
    uint v161 = v10.x;
    uint v167 = t1_128.Load((1324u + ((v24 & 3u) << 2u)));
    float v170 = input.position.w;
    if (v167 == 1065353216u)
    {
        v241 = v154;
    }
    else
    {
        uint v175 = (v24 >> 2u) & 12u;
        float v177 = asfloat(t1_130.Load((68u + v175)));
        uint v181 = (uint(v177) * uint(v11)) + uint(v13);
        uint v184 = 1u << (v181 & 31u);
        uint v185 = (v181 >> 5u) << 2u;
        uint v189 = t1_252.Load((((v161 >> 5u) << 2u) + 344u));
        uint v190 = v189;
        uint v192 = (v190 >> 26u) & 12u;
        bool v193 = int(v190) < 0;
        uint v194 = v190 & 268435455u;
        uint v196 = v190 << 4u;
        ByteAddressBuffer v201 = ResourceDescriptorHeap[(min((v193 ? 606783u : v194), 999999u))];
        uint v202 = min((v185 + (v193 ? v196 : v192)), 0x7fffffc0u);
        uint v203 = v201.Load(v202);
        if (0u == (v184 & v203))
        {
            v238 = v154;
        }
        else
        {
            float2 v209 = asfloat(t1_130.Load2((8u + v175)));
            float v210 = v209.x;
            uint v214 = t1_131.Load((16u + ((v24 >> 4u) & 12u)));
            bool v216 = v214 == 0u;
            if (v210 == 0.0f)
            {
                v231 = 0.0f;
            }
            else
            {
                float4 v223 = t2_22.Load(int3(uint(v13), uint(v11), 0u));
                float v229 = v210 * (1.0f / ((v209.y + 1.0f) - v223.x));
                v231 = v229;
            }
            bool v232 = v170 > v231;
            bool v234 = !(v232 || v216);
            v238 = (v154 && v234);
        }
        v241 = v238;
    }

    // Build the glass material and its tangent frame.
    SamplerState v246 = SamplerDescriptorHeap[67u];
    float v254 = mad(v104, v104, (mad(v110, v110, (v107 * v107))));
    float v255 = mad(v108, v108, (mad(v105, v105, (v111 * v111))));
    float v256 = mad(v122, v122, (mad(v120, v120, (v121 * v121))));
    float v258 = rsqrt((max(v254, asfloat(0x00800000u))));
    uint4 v260 = asuint(cb128[(1u + v4)]);
    uint v261 = v260.z;
    uint v262 = v260.w;
    float4 v264 = cb128[(2u + v4)];
    uint v266 = min((v95 & 134217727u), 606782u);
    Texture2D<float4> v268 = ResourceDescriptorHeap[v266];
    float4 v269 = v268.Sample(v246, float2(v67, v68));
    float v270 = v269.x;
    float v271 = v269.y;
    float v272 = v269.w;
    uint v274 = min((v91 & 134217727u), 606782u);
    Texture2D<float4> v276 = ResourceDescriptorHeap[v274];
    float4 v277 = v276.Sample(v246, float2(v67, v68));
    float v278 = v277.x;
    float v279 = v277.y;
    float v280 = v264.y;
    float4 v282 = cb128[(8u + v4)];
    float v283 = v282.z;
    float v285 = rsqrt((max(v255, asfloat(0x00800000u))));
    float v287 = rsqrt((max(v256, asfloat(0x00800000u))));
    float v288 = v258 * v107;
    float v289 = v258 * v110;
    float v290 = v285 * v111;
    float v291 = v285 * v108;
    float v292 = v285 * v105;
    float v293 = v287 * v121;
    float v294 = v287 * v120;
    bool v295 = v280 == 0.0f;
    float v296 = v287 * v122;
    float v297 = v258 * v104;
    float v298 = 1.0f - v272;
    float v301 = v283 * v298;
    float v303 = mad((-v298), v283, 1.0f);
    float v305 = asfloat(v262) + (saturate((v298 - v283)));
    if (v295)
    {
        v340 = v261;
    }
    else
    {
        float v307 = asfloat(v261);
        float v308 = 1.0f - v307;
        float2 v312 = asfloat(t2_2.Load2((988u + ((v24 >> 24u) & 12u))));
        float v313 = v312.x;
        float v317 = v279 - v313;
        float v319 = v317 * (1.0f / (-v313));
        bool v320 = v317 == 0.0f;
        float v322 = saturate((v320 ? 0.0f : v319));
        float v323 = v317 * (1.0f / v312.y);
        float v325 = saturate((v320 ? 0.0f : v323));
        float v334 = max(((v322 * v322) * mad(-2.0f, v322, 3.0f)), ((v325 * v325) * mad(v325, -2.0f, 3.0f)));
        uint v337 = asuint((mad((-v334), (v280 * v308), mad(v280, v308, v307))));
        v340 = v337;
    }
    SamplerState v342 = SamplerDescriptorHeap[82u];
    uint v344 = min((v87 & 134217727u), 606782u);
    Texture2D<float4> v346 = ResourceDescriptorHeap[v344];
    float4 v347 = v346.Sample(v342, float2(v67, v68));
    float v348 = v347.x;
    float v349 = v347.y;
    float v350 = v347.z;
    float v351 = v347.w;
    if (((asuint(cb128[(21u + v4)])).w) == 0u)
    {
        v376 = v68;
        v377 = v67;
    }
    else
    {
        float v359 = (cb128[(21u + v4)]).w;
        float v362 = -(trunc((asfloat(0x3b360b60u) * v359)));
        float v363 = mad(asfloat(0x3b360b60u), v359, v362);
        float v366 = (v363 - round(v363)) * asfloat(0x40c90fdbu);
        float v367 = sin(v366);
        float v368 = cos(v366);
        v376 = (mad(v368, v68, (v367 * v67)));
        v377 = (mad(v368, v67, (-(v367 * v68))));
    }
    float4 v381 = cb128[(20u + v4)];
    SamplerState v383 = SamplerDescriptorHeap[75u];
    float v384 = v381.z;
    float v385 = v381.w;
    bool v386 = 24.0f == v384;
    bool v387 = 24.0f == v385;
    if (v387 && v386)
    {
        v529 = 0.5f;
        v530 = 0.0f;
        v531 = 0.0f;
    }
    else
    {
        uint4 v391 = asuint(cb128[(21u + v4)]);
        uint v393 = v391.y;
        float v394 = input.t1.w;
        float v395 = v384 * v394;
        float v396 = v385 * v394;
        float v397 = asfloat(v391.x);
        bool v398 = v397 < 0.0f;
        float v403 = mad((v398 ? 0.0f : 1.0f), (v397 - v270), v270);
        if (asfloat(v393) >= 0.0f)
        {
            v424 = v393;
        }
        else
        {
            uint v407 = (uint((16.0f * v271))) << 1u;
            uint4 v409 = asuint(cb128[(24u + v4)]);
            uint v418 = (ubfe(2u, v407, v409.y) << 2u) | ubfe(2u, v407, v409.x);
            float v420 = float((v418 | (ubfe(2u, v407, v409.z) << 4u)));
            v424 = asuint(v420);
        }
        float v427 = (cb128[(21u + v4)]).z;
        float v430 = v395 * v377;
        float v431 = v396 * v376;
        float v432 = round((trunc(asfloat(v424))));
        uint v435 = min((v99 & 134217727u), 606782u);
        Texture2DArray<float4> v437 = ResourceDescriptorHeap[v435];
        // The two jittered taps use the same unperturbed UV gradients.
        float3 detail = arrayDetail(v437, v383, t2_20, SamplerDescriptorHeap[66u],
                                    float2(v430, v431), v432, v427);
        v516 = detail.x;
        v517 = detail.y;
        v518 = detail.z;
        float v522 = v381.y * v403;
        v529 = (mad((-0.5f + v518), v403, 0.5f));
        v530 = (v522 * mad(v516, 2.0f, -1.0f));
        v531 = (v522 * mad(v517, 2.0f, -1.0f));
    }
    float v536 = (cb128[(7u + v4)]).x;
    bool v537 = v536 < 1.0f;
    bool v538 = v536 > 1.0f;
    bool v539 = v537 || v538;
    float v541 = saturate(mad(v529, -2.0f, 1.0f));
    uint v543 = min((v103 & 134217727u), 606782u);
    Texture2D<float4> v545 = ResourceDescriptorHeap[v543];
    float4 v546 = v545.Sample(v383, float2(v67, v68));
    float4 v550 = cb128[(22u + v4)];
    float v551 = v550.x;
    float v552 = v550.y;
    float v553 = v550.z;
    uint v558 = t2_10.Load((124u + v26));
    uint v559 = v558;
    bool v561 = (abs(((cb128[(10u + v4)]).x))) > 0.0f;
    bool v562 = v559 == 0u;
    float v563 = mad(v546.y, 2.0f, -1.0f);
    float v564 = mad(v546.x, 2.0f, -1.0f);
    float v569 = (mad(v564, (-v530), (-(v563 * v531)))) + 2.0f;
    float v570 = v569 * 0.5f;
    float v571 = mad(v570, v563, v531);
    float v572 = mad(v570, v564, v530);
    float v575 = v536 * v572;
    float v577 = mad((-v572), v572, (mad((-v571), v571, 1.0f)));
    float v579 = v536 * v571;
    float v580 = sqrt((max(asfloat(0x38d1b717u), v577)));
    float v584 = v539 ? v579 : v571;
    float v585 = mad(v293, v584, (v580 * v288));
    float v586 = mad(v294, v584, (v580 * v289));
    float v587 = mad(v296, v584, (v580 * v297));
    float v588 = mad(v552, v541, v279);
    float v589 = v539 ? v575 : v572;
    float v590 = mad(v290, v589, v585);
    float v591 = mad(v292, v589, v586);
    float v592 = mad(v291, v589, v587);
    float v598 = 0.5f * (saturate(mad(v529, 2.0f, -1.0f)));
    float v600 = mad((mad(saturate(v529), 2.0f, -1.0f)), v551, 1.0f);
    float v601 = mad(v598, v553, v588);
    float v602 = mad(v592, v592, (mad(v591, v591, (v590 * v590))));
    float v603 = v600 * v349;
    float v604 = v600 * v348;
    float v606 = rsqrt((max(v602, asfloat(0x00800000u))));
    float v607 = v600 * v350;
    float v608 = v591 * v606;
    float v609 = v590 * v606;
    float v610 = v592 * v606;
    // Keep the original y, x, z order of the squared gradient sum.
    float3 normal = float3(v609, v608, v610);
    float3 normalDx = ddx_coarse(normal);
    float3 normalDy = ddy_coarse(normal);
    float varianceX = mad(normalDx.z, normalDx.z,
                          mad(normalDx.y, normalDx.y, normalDx.x * normalDx.x));
    float varianceY = mad(normalDy.z, normalDy.z,
                          mad(normalDy.y, normalDy.y, normalDy.x * normalDy.x));
    float normalVariance = varianceY + varianceX;
    if (v562)
    {
        v677 = 0xffffffffu;
    }
    else
    {
        uint v615 = t1_128.Load((1804u + ((v24 & 3u) << 2u)));
        if ((v615 & 8388608u) == 0u)
        {
            v642 = 0u;
        }
        else
        {
            uint v620 = uint(v11);
            uint2 v626 = t1_128.Load2((900u + ((v24 & 3u) << 2u)));
            uint v632 = min((v626.x + 0xffffffffu), uint(v13));
            uint4 v633 = t2_19.Load(int3(v632, (min((v626.y + 0xffffffffu), (v620 >> 4u))), 0u));
            bool v638 = 0u != (v633.x & (1u << (15u & v620)));
            v642 = (v638 ? 1u : 0u);
        }
        // Modes 1 and 3 use complementary stencil tests. Both compare the
        // same depth when their stencil condition passes.
        bool stencil = v642 != 0u;
        bool testDepth = (v559 == 1u && !stencil) || (v559 == 3u && stencil);
        bool covered = v559 == 2u ? stencil : v559 != 1u;
        if (testDepth)
        {
            float depth = t2_33.Load(int3(int2(input.position.xy), 0)).x;
            covered = v124 <= depth && abs(depth) > 0.0f;
        }
        v677 = covered ? 0xffffffffu : 0u;
    }
    bool v678 = 0xffffffffu == v677;
    bool v679 = v241 && v678;
    // Each test only removes coverage. Vote once on the intersection after
    // the derivatives, retaining all four lanes if any real pixel survives.
    uint live = uint(v679 && !IsHelperLane());
    uint rowLive = live | QuadReadAcrossX(live);
    if ((rowLive | QuadReadAcrossY(rowLive)) == 0u)
    {
        discard;
        return output;
    }
    // All helpers in each surviving quad continue through lighting.
    // Mode 3 only needs the camera if it reaches the reflection path.
    Buf view = cbv(t1_252.Load(((v10.y >> 5u) << 2u) + 28u));
    float3 camera = 0.0f;
    float v698 = input.t3.z;
    if (v559 != 3u)
    {
        float v701 = v11 + v11;
        float v702 = v13 + v13;
        uint v705 = (asuint(cb130[(147u + v4)])).x;
        uint v707 = (v24 >> 2u) & 12u;
        float3 v709 = asfloat(t1_130.Load3((40u + v707)));
        float2 v714 = asfloat(t1_130.Load2((76u + v707)));
        camera = asfloat(view.L3(192u));
        float v732 = camera.z;
        float v733 = asfloat(v705);
        float v738 = mad((mad((-v701), v714.y, 1.0f)), v709.y, v709.z);
        float v739 = mad(v709.x, mad(v702, v714.x, -1.0f), v738);
        if (v733 != -1.0f)
        {
            v746 = v705;
        }
        else
        {
            v746 = ((asuint(cb130[(116u + v4)])).w);
        }
        float v747 = v698 - v732;
        float v749 = asfloat(v746) - v747;
        if (0.0f <= v749)
        {
            v810 = v749;
        }
        else
        {
            if (v559 != 2u)
            {
                uint v760 = uint(int(v13));
                uint v761 = uint(int(v11));
                float4 v762 = t2_41.Load(int3(v760, v761, 0u));
                float v763 = v762.x;
                float4 v764 = t2_27.Load(int3(v760, v761, 0u));
                float v765 = v764.x;
                bool v766 = 0.0f < v763;
                bool v767 = 0.0f < v765;
                if (v767 || v766)
                {
                    bool v771 = v765 > v763;
                    if (v771)
                    {
                        uint v777 = t1_128.Load((880u + ((v24 & 3u) << 2u)));
                        v780 = v777;
                    }
                    else
                    {
                        v780 = 3296329728u;
                    }
                    if (v771)
                    {
                        v797 = v780;
                    }
                    else
                    {
                        float2 v783 = asfloat(t1_130.Load2((8u + v707)));
                        float v784 = v783.x;
                        float v789 = v784 * (1.0f / ((v783.y + 1.0f) - v763));
                        bool v790 = v784 == 0.0f;
                        float v792 = -v732;
                        uint v794 = asuint((mad((v790 ? 0.0f : v789), v739, v792)));
                        v797 = v794;
                    }
                }
                else
                {
                    v797 = 3296329728u;
                }
                float v798 = asfloat(v797);
                bool v799 = -1000.0f < v798;
                bool v800 = -1000.0f > v798;
                bool v801 = v799 || v800;
                v806 = ((asfloat((v801 ? v797 : v746))) - v747);
            }
            else
            {
                v806 = (v733 - v747);
            }
            v810 = max(0.0f, v806);
        }
        v812 = v810;
    }
    else
    {
        v812 = 0.0f;
    }
    float4 v817 = t2_37.Load(int3(uint(v13), uint(v11), 0u));
    float v818 = v817.y;
    if (0u == asuint(v818))
    {
        v839 = 0u;
    }
    else
    {
        float2 v825 = asfloat(t1_130.Load2((8u + ((v24 >> 2u) & 12u))));
        float v833 = mad((1.0f / ((v825.y + 1.0f) - v818)), (-v825.x), v170);
        bool v835 = abs(v833) <= (asfloat(0x3c23d70au) * v170);
        v839 = (v835 ? 0xffffffffu : 0u);
    }
    SamplerState v841 = SamplerDescriptorHeap[65u];
    uint v842 = v260.y;
    float v843 = v282.w;
    float v844 = saturate(v601);
    float v846 = saturate((v303 + v303));
    float v849 = saturate(((0.5f - v301) * 2.0f));
    float v850 = input.color1.z;
    float v851 = -1.0f + v850;
    float v852 = v846 * v846;
    float v853 = mad(v846, -2.0f, 3.0f);
    float v854 = input.t3.y;
    float v855 = v854 * v854;
    float v856 = v849 * v849;
    float v857 = mad(v849, -2.0f, 3.0f);
    float v858 = input.color1.y;
    float v859 = -1.0f + v858;
    float v861 = mad(v852, v853, (-v303));
    float v862 = input.t3.x;
    float v863 = mad(v862, v862, v855);
    float v864 = input.color1.x;
    float v865 = -1.0f + v864;
    float v866 = v856 * v857;
    float v867 = mad(v843, v861, v303);
    float v868 = mad(v698, v698, v863);
    uint v869 = v24 >> 4u;
    float v871 = asfloat(t1_131.Load((v869 & 12u)));
    float v872 = v871;
    float4 v874 = cb128[(9u + v4)];
    float v875 = v874.x;
    float v876 = v874.y;
    float v877 = v874.z;
    float v878 = v843 * v866;
    float v879 = mad(v867, v865, 1.0f);
    float v881 = rsqrt((max(v868, asfloat(0x00800000u))));
    float v882 = mad(v867, v859, 1.0f);
    float v883 = mad(v867, v851, 1.0f);
    float v884 = v854 * v881;
    float v885 = v862 * v881;
    float v886 = v698 * v881;
    float v887 = v609 * v884;
    bool v888 = asfloat(0x3d25aee6u) > v875;
    bool v889 = asfloat(0x3d25aee6u) > v876;
    bool v890 = asfloat(0x3d25aee6u) > v877;
    float v894 = asfloat(0xbd9e8391u) + v877;
    float v895 = asfloat(0xbd9e8391u) + v876;
    float v897 = mad((-v610), v886, (mad(v608, (-v885), (-v887))));
    float v898 = asfloat(0xbd9e8391u) + v875;
    float v900 = mad((v889 ? 0.0f : 1.0f), v895, asfloat(0x3d9e8391u));
    float v902 = mad((v890 ? 0.0f : 1.0f), v894, asfloat(0x3d9e8391u));
    float v904 = saturate((1.0f - v897));
    float v908 = mad((v888 ? 0.0f : 1.0f), v898, asfloat(0x3d9e8391u));
    float v912 = mad(v902, v877, (-v883));
    float v913 = v904 * v904;
    float v915 = mad((asfloat(v842) + 1.0f), v844, (-v844));
    float v918 = mad((mad(v900, v876, (-v882))), v878, v882);
    float v920 = v913 * v913;
    float v921 = mad((mad(v908, v875, (-v879))), v878, v879);
    float v922 = v607 * mad(v912, v878, v883);
    float v924 = v603 * v918;
    float v925 = v604 * v921;
    float v927 = mad(((v920 * v920) * v913), v915, v844);
    if (!(asfloat(0x38d1b717u) < v812))
    {
        v1186 = 0.0f;
        v1187 = 0.0f;
        v1188 = 0.0f;
    }
    else
    {
        float v945 = camera.x;
        float v946 = camera.y;
        uint4 v948 = asuint(cb130[(115u + v4)]);
        uint v949 = v948.x;
        uint v950 = v948.y;
        uint v951 = v948.z;
        uint v952 = v948.w;
        uint4 v954 = asuint(cb130[(116u + v4)]);
        uint v955 = v954.x;
        uint v956 = v954.y;
        uint v957 = v954.z;
        if ((v952 & 8u) == 0u)
        {
            v1088 = v949;
            v1089 = v950;
            v1090 = v951;
            v1091 = v955;
            v1092 = v956;
            v1093 = v957;
        }
        else
        {
            float v969 = v854 - v946;
            float v970 = v862 - v945;
            uint v974 = t1_252.Load((((v161 >> 5u) << 2u) + 1028u));
            uint v975 = v974;
            bool v976 = int(v975) < 0;
            uint v977 = v975 & 268435455u;
            uint v979 = v975 << 4u;
            uint v980 = v976 ? v979 : 0u;
            ByteAddressBuffer v983 = ResourceDescriptorHeap[(min((v976 ? 606783u : v977), 999999u))];
            float4 v984 = asfloat(v983.Load4(v980));
            float v987 = v984.z;
            float v988 = v984.w;
            float4 v990 = asfloat(v983.Load4((v980 + 16u)));
            float v991 = v990.x;
            float v992 = v990.y;
            float v993 = v990.z;
            float v994 = v990.w;
            float v995 = 1.0f / v993;
            float v996 = v970 - v991;
            float v997 = v970 - v984.x;
            float v998 = v969 - v992;
            float v999 = v969 - v984.y;
            float v1000 = 1.0f / v994;
            float v1001 = mad(v993, -0.5f, v970);
            float v1002 = mad(v994, -0.5f, v969);
            float v1003 = 1.0f / v987;
            float v1004 = v996 * v995;
            bool v1005 = v996 == 0.0f;
            float v1006 = v1005 ? 0.0f : v1004;
            float v1007 = v1001 - v991;
            float v1008 = v1002 - v992;
            float v1009 = 1.0f / v988;
            float v1011 = mad((-v998), v1000, 1.0f);
            float v1012 = v997 * v1003;
            bool v1013 = v997 == 0.0f;
            float v1014 = v1013 ? 0.0f : v1012;
            float v1016 = mad((-v999), v1009, 1.0f);
            float4 v1017 = t2_31.SampleLevel(v841, float2(v1006, v1011), 0.0f);
            float v1018 = v1017.x;
            float v1019 = v1017.y;
            float v1020 = v1017.z;
            float v1021 = v1017.w;
            float4 v1022 = t2_25.SampleLevel(v841, float2(v1014, v1016), 0.0f);
            float v1023 = v1022.x;
            float v1024 = v1022.y;
            float v1025 = v1022.z;
            float v1026 = v1022.w;
            float4 v1027 = t2_40.SampleLevel(v841, float2(v1006, v1011), 0.0f);
            float v1028 = v1027.x;
            float v1029 = v1027.y;
            float v1030 = v1027.z;
            float v1031 = v1027.w;
            float4 v1032 = t2_23.SampleLevel(v841, float2(v1014, v1016), 0.0f);
            float v1033 = v1032.x;
            float v1034 = v1032.y;
            float v1035 = v1032.z;
            float v1036 = v1032.w;
            float v1040 = 1.0f / (v994 * 0.5f);
            float v1041 = abs(v1007);
            float v1042 = v1041 * (1.0f / (v993 * 0.5f));
            bool v1043 = v1041 == 0.0f;
            float v1045 = saturate((v1043 ? 0.0f : v1042));
            float v1046 = abs(v1008);
            float v1047 = v1046 * v1040;
            bool v1048 = v1046 == 0.0f;
            float v1051 = max(v1045, (saturate((v1048 ? 0.0f : v1047))));
            float v1053 = asfloat(0x40a00001u) * (asfloat(0xbf4ccccdu) + v1051);
            float v1054 = saturate(v1053);
            float v1057 = (v1054 * v1054) * mad(-2.0f, v1054, 3.0f);
            float v1058 = v1023 - v1018;
            float v1059 = v1024 - v1019;
            float v1060 = v1025 - v1020;
            float v1061 = v1026 - v1021;
            float v1062 = v1033 - v1028;
            float v1063 = v1034 - v1029;
            float v1064 = v1035 - v1030;
            float v1065 = v1036 - v1031;
            float v1066 = mad(v1057, v1059, v1019);
            float v1067 = mad(v1057, v1060, v1020);
            float v1068 = mad(v1057, v1061, v1021);
            float v1069 = mad(v1057, v1058, v1018);
            float v1070 = mad(v1057, v1062, v1028);
            float v1071 = mad(v1057, v1063, v1029);
            float v1072 = mad(v1057, v1065, v1031);
            float v1073 = mad(v1057, v1064, v1030);
            uint v1075 = asuint((v1069 * v1068));
            uint v1077 = asuint((v1066 * v1068));
            uint v1079 = asuint((v1067 * v1068));
            uint v1081 = asuint((v1070 * v1072));
            uint v1083 = asuint((v1071 * v1072));
            uint v1085 = asuint((v1073 * v1072));
            v1088 = v1075;
            v1089 = v1077;
            v1090 = v1079;
            v1091 = v1081;
            v1092 = v1083;
            v1093 = v1085;
        }
        if ((v952 & 40u) != 40u)
        {
            v1123 = v1088;
            v1124 = v1089;
            v1125 = v1090;
            v1126 = v1091;
            v1127 = v1092;
            v1128 = v1093;
        }
        else
        {
            uint v1100 = asuint((asfloat(v949) * asfloat(v1088)));
            uint v1104 = asuint((asfloat(v950) * asfloat(v1089)));
            uint v1108 = asuint((asfloat(v951) * asfloat(v1090)));
            uint v1112 = asuint((asfloat(v955) * asfloat(v1091)));
            uint v1116 = asuint((asfloat(v956) * asfloat(v1092)));
            uint v1120 = asuint((asfloat(v957) * asfloat(v1093)));
            v1123 = v1100;
            v1124 = v1104;
            v1125 = v1108;
            v1126 = v1112;
            v1127 = v1116;
            v1128 = v1120;
        }
        if ((v952 & 16u) == 0u)
        {
            v1169 = v1123;
            v1170 = v1124;
            v1171 = v1125;
            v1172 = v1126;
            v1173 = v1127;
            v1174 = v1128;
        }
        else
        {
            float4 v1133 = cb130[(112u + v4)];
            float v1137 = v1133.w;
            float4 v1139 = cb130[(113u + v4)];
            float v1143 = asfloat(v1123);
            float v1144 = v1133.x - v1143;
            float v1145 = asfloat(v1124);
            float v1146 = v1133.y - v1145;
            float v1147 = asfloat(v1125);
            float v1148 = v1133.z - v1147;
            float v1149 = asfloat(v1126);
            float v1150 = v1139.x - v1149;
            float v1151 = asfloat(v1127);
            float v1152 = v1139.y - v1151;
            float v1153 = asfloat(v1128);
            float v1154 = v1139.z - v1153;
            uint v1156 = asuint(mad(v1137, v1144, v1143));
            uint v1158 = asuint(mad(v1137, v1146, v1145));
            uint v1160 = asuint(mad(v1137, v1148, v1147));
            uint v1162 = asuint(mad(v1137, v1150, v1149));
            uint v1164 = asuint(mad(v1137, v1152, v1151));
            uint v1166 = asuint(mad(v1137, v1154, v1153));
            v1169 = v1156;
            v1170 = v1158;
            v1171 = v1160;
            v1172 = v1162;
            v1173 = v1164;
            v1174 = v1166;
        }
        v1186 = (max(asfloat(v1174), asfloat(v1171)));
        v1187 = (max(asfloat(v1173), asfloat(v1170)));
        v1188 = (max(asfloat(v1172), asfloat(v1169)));
    }
    float v1191 = (cb128[(15u + v4)]).x;
    float v1192 = saturate(v351);
    float v1193 = v282.y;
    float v1194 = saturate(v305);
    float v1195 = input.color0.w;
    float v1196 = v1192 * v1195;
    bool v1197 = v1191 < 0.0f;
    float4 v1199 = cb128[(11u + v4)];
    float v1200 = v1199.x;
    float v1201 = v1199.y;
    float v1202 = v1199.z;
    float v1203 = v1199.w;
    float4 v1205 = cb128[(12u + v4)];
    float v1206 = v1205.x;
    float v1207 = v1205.y;
    float v1208 = v1205.z;
    float v1209 = v1205.w;
    float4 v1211 = cb128[(13u + v4)];
    float v1213 = v1211.y;
    float4 v1216 = cb128[(14u + v4)];
    float v1217 = v1216.x;
    float v1218 = v1216.y;
    float v1219 = v1216.z;
    float v1220 = v1216.w;
    float v1222 = -1.0f + v924;
    float v1223 = -1.0f + v922;
    float v1225 = -1.0f + v925;
    bool v1226 = v1193 <= 0.0f;
    float v1227 = mad(v297, v886, (mad(v289, v885, (v288 * v884))));
    float v1229 = max(asfloat(0x38d1b717u), abs(v1227));
    float v1230 = mad(v1211.w, v1194, v1211.x);
    float v1231 = input.t14.x;
    float v1232 = v1200 * v1231;
    bool v1233 = v1218 > 0.0f;
    float v1234 = input.t21.z;
    float v1235 = v1208 * v1234;
    float v1236 = input.t21.y;
    float v1237 = v1207 * v1236;
    float v1238 = max(0.0f, v1230);
    float v1239 = input.t14.z;
    float v1240 = v1202 * v1239;
    float v1241 = 1.0f / v1229;
    float v1242 = 1.0f - v1220;
    float v1243 = mad(v1225, v1203, 1.0f);
    float v1244 = v1238 - v1191;
    float v1245 = mad(v1222, v1203, 1.0f);
    float v1246 = input.t14.y;
    float v1247 = v1201 * v1246;
    float v1249 = mad((-v925), v1209, 1.0f);
    float v1250 = input.t21.x;
    float v1251 = v1206 * v1250;
    float v1252 = mad(v1244, v1195, v1191);
    float v1253 = 1.0f / v1219;
    uint v1254 = asuint(v1253);
    float v1255 = v1247 * v1245;
    uint v1258 = t1_131.Load((20u + (v869 & 12u)));
    uint v1259 = v1258;
    float v1260 = mad(v1223, v1203, 1.0f);
    float v1262 = mad((-v924), v1209, 1.0f);
    float v1263 = v1213 * v1194;
    float v1264 = 1.0f / v1242;
    uint v1265 = asuint(v1264);
    float v1266 = v1232 * v1243;
    uint v1267 = 2147483647u & v1254;
    float v1269 = v1197 ? v1238 : v1252;
    float v1270 = (v1233 ? v1241 : v1229) * v1269;
    bool v1271 = isinf(v1253);
    float v1273 = mad((-v922), v1209, 1.0f);
    float v1274 = mad(v1251, v1249, v1266);
    float v1275 = v1197 ? v1196 : v1192;
    float v1276 = v1275 - v1220;
    float v1277 = min(v1217, v1270);
    uint v1279 = 2147483647u & v1265;
    bool v1280 = isinf(v1264);
    float v1281 = v1240 * v1260;
    float v1284 = asfloat((v1271 ? v1267 : v1254)) * v1275;
    float v1286 = mad(v1237, v1262, v1255);
    float v1288 = mad(abs(v1218), (v1277 - v1269), v1269);
    float v1289 = mad(v1235, v1273, v1281);
    float v1291 = asfloat((v1280 ? v1279 : v1265)) * v1276;
    if (v1226)
    {
        v1342 = v927;
    }
    else
    {
        float v1313 = asfloat(t1_128.Load((1568u + ((v24 & 3u) << 2u))));
        float v1334 = (v1193 * asfloat(0x3e22f983u)) * normalVariance;
        float v1336 = min(asfloat(0x3e3851ecu), (v1334 * (v1313 + 1.0f)));
        v1342 = (saturate((sqrt(v1336) + v927)));
    }
    bool v1343 = 0.0f < v1263;
    float v1345 = mad(asfloat(0x3d23d70au), asfloat(v340), asfloat(0x3d23d70au));
    float v1346 = saturate(v1345);
    float v1348 = saturate((1.0f - v278));
    float v1350 = mad((v925 - v1346), v278, v1346);
    float v1352 = mad((v924 - v1346), v278, v1346);
    float v1354 = 16.5f * v1352;
    float v1355 = mad((v922 - v1346), v278, v1346);
    float v1356 = v1348 * v925;
    float v1357 = v1348 * v924;
    float v1358 = v1348 * v922;
    float v1360 = mad(16.5f, v1355, mad(16.5f, v1350, v1354));
    if (v1343)
    {
        float v1363 = saturate(v1263);
        float v1364 = asfloat(0x3e4ccccdu) * v1363;
        float v1366 = saturate((v1363 + v1363));
        bool v1367 = 0.0f < v1364;
        float v1370 = 1.0f / (max(asfloat(0x38d1b717u), v1364));
        float v1371 = mad((v1366 * v1366), asfloat(0x3dbb208eu), asfloat(0xbdc4f9d9u));
        float v1373 = exp2((v1370 * v1371));
        float v1376 = (0.25f * v1373) * mad(v1373, v1373, 3.0f);
        float v1382 = asfloat(0x3f666666u) * (saturate(((v1363 + -0.5f) * 2.0f)));
        v1385 = (mad(asfloat(0xbf19999au), v1366, 1.0f));
        v1386 = asuint(v1382);
        v1387 = (v1367 ? v1376 : 0.0f);
    }
    else
    {
        v1385 = 1.0f;
        v1386 = 0u;
        v1387 = 0.0f;
    }
    float v1389 = max(asfloat(0x38d1b717u), abs(v897));
    float v1391 = v1389 * v1389;
    bool v1392 = 0.0f < v812;
    float v1393 = max(asfloat(0x3a83126fu), (v1342 * v1342));
    float v1397 = mad(v1391, (mad((-v1393), v1393, 1.0f)), (v1393 * v1393));
    float v1399 = asfloat(0x3f8b2164u) * (asfloat(0xbda3d70au) + v1342);
    float v1400 = saturate(v1399);
    if (v1392)
    {
        float v1403 = sqrt(v1350);
        float v1404 = sqrt(v1352);
        float v1405 = sqrt(v1355);
        float v1406 = mad(asfloat(0xbea8f5c4u), v1403, asfloat(0x40151eb8u));
        float v1407 = mad(asfloat(0xbea8f5c4u), v1404, asfloat(0x40151eb8u));
        float v1408 = 1.0f / v1406;
        float v1409 = mad(asfloat(0xbea8f5c4u), v1405, asfloat(0x40151eb8u));
        float v1410 = 1.0f / v1407;
        float v1411 = mad(asfloat(0x40151eb8u), v1403, asfloat(0xbea8f5c4u));
        float v1412 = mad(asfloat(0x40151eb8u), v1404, asfloat(0xbea8f5c4u));
        float v1413 = 1.0f / v1409;
        float v1414 = mad(asfloat(0x40151eb8u), v1405, asfloat(0xbea8f5c4u));
        float v1415 = v1411 * v1408;
        bool v1416 = v1411 == 0.0f;
        float v1418 = saturate((v1416 ? 0.0f : v1415));
        float v1419 = v1412 * v1410;
        bool v1420 = v1412 == 0.0f;
        float v1422 = saturate((v1420 ? 0.0f : v1419));
        float v1424 = v1414 * v1413;
        bool v1425 = v1414 == 0.0f;
        float v1427 = saturate((v1425 ? 0.0f : v1424));
        v1431 = (v1418 * v1418);
        v1432 = (v1427 * v1427);
        v1433 = (v1422 * v1422);
    }
    else
    {
        v1431 = v1350;
        v1432 = v1355;
        v1433 = v1352;
    }
    float3 v1443 = asfloat(t2_2.Load3((576u + ((v24 >> 24u) & 12u))));
    float v1444 = v1443.x;
    float v1445 = v1443.y;
    float v1446 = v1443.z;
    float4 v1450 = cb129[(33u + v4)];
    float4 v1456 = cb129[(34u + v4)];
    float4 v1462 = cb129[(35u + v4)];
    float v1473 = mad(v1450.z, v698, (mad(v1450.y, v854, (v1450.x * v862))));
    float v1474 = mad(v1456.z, v698, (mad(v1456.y, v854, (v1456.x * v862))));
    float v1475 = mad(v1462.z, v698, (mad(v1462.y, v854, (v1462.x * v862))));
    float v1476 = v1450.w + v1473;
    float v1477 = v1456.w + v1474;
    float v1478 = v1462.w + v1475;
    float v1479 = mad(v1476, 2.0f, -1.0f);
    float v1481 = mad(v1477, 2.0f, -1.0f);
    bool v1484 = abs(v1479) > 1.0f;
    bool v1486 = abs(v1481) > 1.0f;
    uint v1487 = 2147483647u & asuint(v1479);
    uint v1488 = 2147483647u & asuint(v1481);
    bool v1489 = v1486 || v1484;
    if (v1489)
    {
        v1503 = 1.0f;
        v1504 = 0.0f;
        v1505 = 0.0f;
        v1506 = 0.0f;
    }
    else
    {
        float v1494 = asfloat(0xbf666666u) + (max(asfloat(v1487), asfloat(v1488)));
        float4 v1497 = t2_18.SampleLevel(smp0, float2(v1476, v1477), 1.0f);
        v1503 = (saturate((10.0f * v1494)));
        v1504 = v1497.x;
        v1505 = v1497.y;
        v1506 = v1497.z;
    }
    float v1513 = max(0.0f, (mad(v1505, v1478, (-v1504))));
    float v1515 = asfloat(0xbfb8aa3bu) * min(v1506, v1513);
    uint v1519 = t1_128.Load((1520u + ((v24 & 3u) << 2u)));
    uint v1520 = v1519;
    uint v1524 = (asuint(cb129[(3u + v4)])).w;
    float v1526 = saturate((exp2(v1515) + v1446));
    float v1529 = mad((v1445 - v1526), v1503, v1526);
    float v1533 = asfloat(0x40b2d2d8u) * (float(((v1520 + 1u) & 63u)));
    if (v1524 == 0u)
    {
        v1789 = 0.0f;
        v1790 = 0u;
    }
    else
    {
        float2 v1538 = asfloat(t1_130.Load2((68u + ((v24 >> 2u) & 12u))));
        float v1539 = v1538.x;
        float4 v1542 = cb129[(0u + v4)];
        float v1543 = v1542.x;
        float v1544 = v1542.y;
        float v1545 = v1542.z;
        float4 v1547 = cb129[(1u + v4)];
        float v1548 = v1547.x;
        float v1549 = v1547.y;
        float v1550 = v1547.z;
        float4 v1552 = cb129[(2u + v4)];
        float v1553 = v1552.x;
        float v1554 = v1552.y;
        float v1555 = v1552.z;
        float v1556 = v1552.w;
        float v1557 = v1538.y * v11;
        float v1558 = v1539 * v13;
        float4 v1560 = cb129[(13u + v4)];
        float v1561 = v1560.x;
        float v1562 = v1560.y;
        float v1563 = v1560.z;
        float v1566 = (cb129[(23u + v4)]).z;
        float4 v1568 = cb129[(9u + v4)];
        float v1569 = v1568.x;
        float v1570 = v1568.y;
        float v1571 = v1568.z;
        uint v1572 = uint(int(v1557));
        uint v1573 = uint(int(v1558));
        float v1574 = v1543 * v862;
        float v1575 = v1544 * v862;
        float v1576 = v1545 * v862;
        float v1577 = float(int(v1572));
        float v1578 = float(int(v1573));
        float v1579 = mad(v1548, v854, v1574);
        float v1580 = mad(v1549, v854, v1575);
        float v1581 = mad(v1550, v854, v1576);
        float v1582 = v1533 + v1577;
        float v1583 = v1533 + v1578;
        float v1584 = mad(v1553, v698, v1579);
        float v1585 = mad(v1554, v698, v1580);
        float v1586 = mad(v1555, v698, v1581);
        float v1588 = mad(-1.5f, v1566, 0.5f);
        float v1589 = mad(v1570, v1585, v1562);
        float v1590 = mad(asfloat(0x3d897143u), v1583, (asfloat(0x3bbf4590u) * v1582));
        float v1591 = mad(v1569, v1584, v1561);
        float v1592 = mad(v1571, v1586, v1563);
        float v1593 = frac(v1590);
        bool v1594 = v1593 >= 1.0f;
        float v1596 = asfloat(0x4253ee82u) * (v1594 ? asfloat(0x3f7fffffu) : v1593);
        float v1597 = frac(v1596);
        bool v1598 = v1597 >= 1.0f;
        float v1602 = max(abs(v1591), abs(v1589));
        float v1604 = mad((-v1556), (v1598 ? asfloat(0x3f7fffffu) : v1597), v1588);
        if (!(v1602 < v1604))
        {
            v1616 = 8u;
        }
        else
        {
            bool v1612 = v167 == 1065353216u;
            v1616 = (v1612 ? 9u : 8u);
        }
        float4 v1618 = cb129[(14u + v4)];
        float4 v1620 = cb129[(15u + v4)];
        float4 v1622 = cb129[(16u + v4)];
        float v1628 = v1620.z;
        float v1629 = v1622.x;
        float4 v1633 = cb129[(10u + v4)];
        float4 v1638 = cb129[(11u + v4)];
        float v1641 = v1638.z;
        float4 v1643 = cb129[(12u + v4)];
        float v1644 = v1643.x;
        uint v1647 = 2u | v1616;
        float v1648 = mad(v1633.x, v1584, v1618.x);
        float v1649 = mad(v1633.y, v1585, v1618.y);
        float v1650 = mad(v1638.x, v1584, v1620.x);
        float v1651 = mad(v1638.y, v1585, v1620.y);
        float v1652 = mad(v1643.y, v1585, v1622.y);
        float v1653 = mad(v1633.z, v1586, v1618.z);
        float v1656 = max(abs(v1648), abs(v1649));
        float v1657 = mad(v1643.z, v1586, v1622.z);
        float v1660 = max(abs(v1650), abs(v1651));
        uint4 v1662 = asuint(cb129[(17u + v4)]);
        uint v1663 = v1662.x;
        uint v1664 = v1662.y;
        uint v1665 = v1662.z;
        uint v1666 = v1662.w;
        uint4 v1668 = asuint(cb129[(18u + v4)]);
        uint v1669 = v1668.x;
        uint v1670 = v1668.y;
        uint v1671 = v1668.z;
        uint v1672 = v1668.w;
        uint4 v1674 = asuint(cb129[(19u + v4)]);
        uint v1675 = v1674.x;
        uint v1676 = v1674.y;
        uint v1677 = v1674.z;
        uint v1678 = v1674.w;
        bool v1679 = v1656 < v1604;
        float3 v1683 = asfloat(t2_11.Load3((272u + ((v24 >> 6u) & 12u))));
        float v1686 = v1683.z;
        uint v1687 = v1679 ? v1647 : v1616;
        float v1688 = mad(v1641, v1586, v1628);
        bool v1689 = v1660 < v1604;
        float v1690 = mad(v1644, v1584, v1629);
        uint v1691 = 4u | v1687;
        float v1694 = max(abs(v1690), abs(v1652));
        uint v1696 = firstbitlow((v1689 ? v1691 : v1687));
        float v1697 = v1683.y * v609;
        bool v1698 = 1u == v1696;
        bool v1699 = 2u == v1696;
        bool v1700 = 3u == v1696;
        float v1701 = float(int(v1696));
        float v1702 = mad(v1683.x, v608, v1697);
        float v1703 = v1698 ? v1649 : v1589;
        float v1704 = v1698 ? v1648 : v1591;
        float v1705 = v1698 ? v1653 : v1592;
        uint v1706 = v1698 ? v1670 : v1669;
        uint v1707 = v1698 ? v1676 : v1675;
        float v1708 = v1699 ? v1651 : v1703;
        float v1709 = v1699 ? v1650 : v1704;
        float v1710 = 0.5f + v1701;
        uint v1711 = v1698 ? v1664 : v1663;
        float v1712 = v1699 ? v1688 : v1705;
        float v1713 = v1700 ? v1652 : v1708;
        float v1714 = v1700 ? v1690 : v1709;
        uint v1715 = v1699 ? v1671 : v1706;
        uint v1716 = v1699 ? v1665 : v1711;
        uint v1717 = v1699 ? v1677 : v1707;
        float v1718 = v1710 + v1713;
        uint v1719 = v1700 ? v1672 : v1715;
        uint v1720 = v1700 ? v1666 : v1716;
        float v1721 = mad(v1686, v610, v1702);
        float v1722 = v1700 ? v1657 : v1712;
        uint v1723 = v1700 ? v1678 : v1717;
        if (v1700)
        {
            float v1728 = (cb129[(28u + v4)]).x;
            v1736 = (asuint((v1728 * asfloat(v1720))));
            v1737 = (asuint((v1728 * asfloat(v1719))));
        }
        else
        {
            v1736 = v1720;
            v1737 = v1719;
        }
        float4 v1740 = cb129[(21u + v4)];
        float v1743 = v1740.z;
        float v1744 = v1740.w;
        float v1745 = 0.5f + v1714;
        float v1746 = 0.25f * v1718;
        float v1747 = 1.0f / v1740.x;
        float v1749 = saturate((v1721 + 1.0f));
        float v1750 = asfloat(v1736);
        float v1751 = v1722 - v1750;
        bool v1755 = 3.0f == asfloat(v1524);
        float v1756 = v1749 * v1747;
        bool v1757 = v1749 == 0.0f;
        float v1759 = min(1.0f, (min(min(v1602, v1656), v1660)));
        float v1760 = asfloat(v1737);
        float v1761 = mad((v1757 ? 0.0f : v1756), v1760, v1750);
        float v1762 = mad(-0.5f, v1743, v1745);
        float v1763 = mad(0.125f, v1744, v1746);
        float v1764 = mad(v1743, 0.5f, v1745);
        float v1767 = mad(-0.125f, v1744, v1746);
        float v1768 = min(v1759, v1694);
        float v1769 = mad(-0.5f, (min(v1761, asfloat(v1723))), v1751);
        float4 v1770 = t2_17.SampleCmpLevelZero(smp1, float2(v1764, v1767), v1769).xxxx;
        float4 v1772 = t2_17.SampleCmpLevelZero(smp1, float2(v1762, v1767), v1769).xxxx;
        float4 v1774 = t2_17.SampleCmpLevelZero(smp1, float2(v1764, v1763), v1769).xxxx;
        float4 v1776 = t2_17.SampleCmpLevelZero(smp1, float2(v1762, v1763), v1769).xxxx;
        float v1779 = mad((v1755 ? v1759 : v1768), asfloat(0x41855556u), -7.0f);
        float v1780 = saturate(v1779);
        float v1783 = (v1772.x + v1770.x) + (v1776.x + v1774.x);
        float v1786 = saturate((mad(v1780, v1780, (0.25f * v1783))));
        v1789 = v1786;
        v1790 = v1717;
    }
    float v1791 = v1789 * v1529;
    if (v1489)
    {
        v1805 = 1.0f;
        v1806 = 0.0f;
        v1807 = 0.0f;
        v1808 = 0.0f;
    }
    else
    {
        float4 v1793 = t2_18.SampleLevel(smp0, float2(v1476, v1477), 1.0f);
        float v1800 = asfloat(0xbf666666u) + (max(asfloat(v1487), asfloat(v1488)));
        v1805 = (saturate((10.0f * v1800)));
        v1806 = v1793.x;
        v1807 = v1793.y;
        v1808 = v1793.z;
    }
    bool v1815 = v1259 == 65535u;
    float v1816 = max(0.0f, (mad(v1807, v1478, (-v1806))));
    float v1818 = asfloat(0xbfb8aa3bu) * min(v1808, v1816);
    float v1821 = saturate((exp2(v1818) + v1446));
    float v1823 = mad((v1445 - v1821), v1805, v1821);
    if (v1815)
    {
        v1864 = 0.0f;
    }
    else
    {
        uint v1828 = (v24 >> 12u) & 12u;
        uint v1830 = min(((v1259 * 48u) | 12u), (0x7fffffc0u - v1828));
        uint v1832 = t2_8.Load((v1830 + v1828));
        uint v1839 = (((v1832 >> 16u) << 5u) | 4u) + ((v24 >> 14u) & 12u);
        uint v1840 = t2_7.Load(v1839);
        if ((v1840 & 4u) == 0u)
        {
            v1864 = 0.0f;
        }
        else
        {
            uint v1848 = t1_252.Load((((v161 >> 5u) << 2u) + 1016u));
            uint v1849 = v1848;
            bool v1850 = int(v1849) < 0;
            uint v1851 = v1849 & 268435455u;
            uint v1853 = v1849 << 4u;
            uint v1855 = min((v1850 ? 606783u : v1851), 999999u);
            ByteAddressBuffer v1857 = ResourceDescriptorHeap[v1855];
            float4 v1859 = asfloat(v1857.Load4(((v1850 ? v1853 : 0u) + 480u)));
            v1864 = v1859.w;
        }
    }
    float v1867 = mad(v886, v610, (mad(v885, v608, (v609 * v884))));
    float v1871 = mad(v1867, -2.0f, -0.0f);
    float v1875 = mad(v608, v1871, v885);
    float v1876 = mad(v609, v1871, v884);
    float v1877 = mad(v610, v1871, v886);
    float v1878 = saturate(v1284);
    float v1879 = max(0.0f, v1288);
    float v1880 = saturate(v1360);
    float v1881 = sqrt(v1397);
    if (!(0.0f < v1791))
    {
        v2400 = 0.0f;
        v2401 = 0.0f;
        v2402 = 0.0f;
        v2403 = 0.0f;
        v2404 = 0.0f;
        v2405 = 0.0f;
        v2406 = 0.0f;
        v2407 = 0.0f;
        v2408 = 0.0f;
        v2409 = v1790;
    }
    else
    {
        uint v1887 = (v24 >> 24u) & 12u;
        float4 v1889 = asfloat(t2_2.Load4((264u + v1887)));
        float v1890 = v1889.x;
        float v1891 = v1889.y;
        float v1892 = v1889.z;
        float v1893 = v1889.w;
        float3 v1895 = asfloat(t2_2.Load3((1996u + v1887)));
        float v1898 = v1895.z;
        float v1899 = mad(v1898, v862, v1895.x);
        float v1900 = mad(v1898, v854, v1895.y);
        if (v559 == 3u) camera = asfloat(view.L3(192u));
        float v1916 = camera.z;
        float4 v1917 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 0.0f), 0.0f);
        float v1918 = v1917.x;
        float v1919 = v1917.y;
        float v1920 = v1917.z;
        float v1921 = v1917.w;
        float4 v1922 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 2.0f), 0.0f);
        float v1923 = v1922.x;
        float v1924 = v1922.y;
        float v1925 = v1922.z;
        float v1926 = v1922.w;
        float4 v1927 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 1.0f), 0.0f);
        float v1928 = v1927.x;
        float v1929 = v1927.y;
        float v1930 = v1927.z;
        float v1931 = v1927.w;
        float4 v1932 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 4.0f), 0.0f);
        float v1933 = v1932.x;
        float v1934 = v1932.y;
        float v1935 = v1932.z;
        float v1936 = v1932.w;
        float4 v1937 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 3.0f), 0.0f);
        float v1938 = v1937.x;
        float v1939 = v1937.y;
        float v1940 = v1937.z;
        float v1941 = v1937.w;
        float4 v1942 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 5.0f), 0.0f);
        float v1943 = v1942.x;
        float v1944 = v1942.y;
        float v1945 = v1942.z;
        float v1946 = v1942.w;
        float4 v1947 = t2_14.SampleLevel(smp0, float3(v1899, v1900, 6.0f), 0.0f);
        float v1948 = v1947.x;
        float v1949 = v1947.y;
        float v1950 = v1947.z;
        float v1951 = v698 - v1916;
        uint v1955 = t1_252.Load((((v161 >> 5u) << 2u) + 244u));
        uint v1956 = v1955;
        bool v1957 = int(v1956) < 0;
        uint v1958 = v1956 & 268435455u;
        uint v1960 = v1956 << 4u;
        uint v1961 = min((v1957 ? 606783u : v1958), 999999u);
        ByteAddressBuffer v1963 = ResourceDescriptorHeap[v1961];
        uint v1965 = (v1956 >> 26u) & 12u;
        float v1968 = asfloat(v1963.Load((84u + (v1957 ? v1960 : v1965))));
        float v1969 = v1968;
        float v1972 = asfloat(t1_129.Load((8u + (v24 & 12u))));
        float v1973 = v1972;
        float3 v1975 = asfloat(t2_2.Load3((236u + v1887)));
        float v1976 = v1975.x;
        float v1977 = v1975.y;
        float v1978 = v1975.z;
        float v1981 = 0.25f * (log2((asfloat(0x3903126fu) * v1951)));
        float v1982 = asfloat(0x3f82fc67u) * v1977;
        float4 v1984 = t2_38.SampleLevel(v841, exp2(v1981), 0.0f);
        float v1985 = v1984.x;
        float v1986 = v1984.y;
        float v1987 = v1984.z;
        float v1988 = asfloat(0x3f82fc67u) * v1978;
        uint v1990 = (v24 >> 6u) & 12u;
        float3 v1992 = asfloat(t2_11.Load3((328u + v1990)));
        float v1993 = v1992.x;
        float v1994 = v1992.y;
        float v1995 = v1992.z;
        float v1999 = mad(v1988, v1925, (asfloat(0x3f62dfcfu) * v1920));
        float v2000 = mad(v1988, v1924, (asfloat(0x3f62dfcfu) * v1919));
        float v2001 = mad(v1988, v1923, (asfloat(0x3f62dfcfu) * v1918));
        float v2002 = asfloat(0x3f5bab79u) * v1977;
        float v2003 = asfloat(0x3f82fc67u) * v1976;
        float v2004 = mad(v1982, v1930, v1999);
        float v2005 = mad(v1982, v1929, v2000);
        float v2006 = mad(v1982, v1928, v2001);
        float v2007 = v1978 * v2002;
        float v2008 = asfloat(0x3f5bab79u) * v1976;
        float v2009 = mad(v2003, v1926, v2004);
        float v2010 = mad(v2003, v1931, v2005);
        float v2011 = mad(v2003, v1921, v2006);
        float v2012 = v1976 * v2002;
        float v2013 = v1978 * v2008;
        float v2014 = mad(v2007, v1935, v2009);
        float v2015 = mad(v2007, v1934, v2010);
        float v2016 = mad(v2007, v1933, v2011);
        float v2017 = v1977 * v1977;
        float v2018 = v1978 * v1978;
        float v2019 = mad(v2013, v1940, v2014);
        float v2020 = mad(v2013, v1939, v2015);
        float v2021 = mad(v2013, v1938, v2016);
        float v2023 = mad(v1976, v1976, (-v2017));
        float v2024 = mad(v2018, asfloat(0x3f3e3d6fu), asfloat(0xbe7da73eu));
        float v2025 = mad(v2012, v1945, v2019);
        float v2026 = mad(v2012, v1944, v2020);
        float v2027 = mad(v2012, v1943, v2021);
        float v2028 = asfloat(0x3edbab79u) * v2023;
        float3 v2030 = asfloat(t2_11.Load3((272u + v1990)));
        float v2031 = v2030.x;
        float v2032 = v2030.y;
        float v2033 = v2030.z;
        float v2034 = mad(v2024, v1950, v2025);
        float v2035 = mad(v2024, v1949, v2026);
        float v2036 = mad(v2024, v1948, v2027);
        float3 v2038 = asfloat(t2_11.Load3((300u + v1990)));
        float v2039 = v2038.x;
        float v2042 = max(asfloat(0x3a83126fu), v1823);
        float v2043 = mad(v2028, v1946, v2034);
        float v2044 = mad(v2028, v1936, v2035);
        float v2045 = mad(v2028, v1941, v2036);
        float v2046 = 1.0f - v1823;
        float v2047 = 1.0f / v2042;
        float v2054 = v1892 * (max(0.0f, (v1973 * v2043)));
        float v2055 = v1892 * (max(0.0f, (v1973 * v2044)));
        float v2056 = v1892 * (max(0.0f, (v1973 * v2045)));
        float v2057 = v1969 * v2038.z;
        float v2058 = v1969 * v2038.y;
        float v2059 = v2054 * v2047;
        float v2060 = v2055 * v2047;
        float v2061 = v2056 * v2047;
        float v2062 = v1969 * v2039;
        float v2063 = v1893 * v2046;
        float v2064 = v2058 * v1986;
        float v2066 = mad((-v2058), v1986, v2060);
        float v2067 = v2057 * v1987;
        float v2069 = mad((-v2057), v1987, v2059);
        float v2070 = v2062 * v1985;
        float v2072 = mad((-v2062), v1985, v2061);
        float v2086 = (mad(v2063, v2069, v2067) * v1791) * mad((v1995 + -1.0f), v872, 1.0f);
        float v2087 = (mad(v2063, v2066, v2064) * v1791) * mad((v1994 + -1.0f), v872, 1.0f);
        float v2088 = mad((v1890 - v1891), v1823, v1891);
        float v2089 = (mad(v2063, v2072, v2070) * v1791) * mad((v1993 + -1.0f), v872, 1.0f);
        if (v1392)
        {
            bool v2092 = 0.0f < v2089;
            bool v2093 = 0.0f < v2087;
            bool v2094 = 0.0f < v2086;
            bool v2095 = v2093 || v2092;
            if (v2094 || v2095)
            {
                float v2100 = max(asfloat(0x38d1b717u), (-v2033));
                float v2102 = asfloat(0xbfb8aa3bu) * v1188;
                float v2103 = asfloat(0xbfb8aa3bu) * v1187;
                float v2104 = asfloat(0xbfb8aa3bu) * v1186;
                float v2106 = 1.0f - min(v2100, 1.0f);
                float v2107 = v2106 * v2106;
                float v2110 = max(0.0f, ((1.0f / v2100) * v812));
                float v2115 = mad(((v2107 * v2107) * v2106), asfloat(0xbf7ae148u), asfloat(0x3f7ae148u));
                float v2117 = exp2((v2103 * v2110));
                float v2118 = exp2((v2104 * v2110));
                float v2119 = v2115 * (exp2((v2102 * v2110)));
                bool v2120 = v2115 == 0.0f;
                float v2121 = v2120 ? 0.0f : v2119;
                float v2122 = v2115 * v2117;
                float v2123 = v2120 ? 0.0f : v2122;
                float v2124 = v2121 * v2089;
                float v2125 = v2115 * v2118;
                float v2126 = v2120 ? 0.0f : v2125;
                float v2127 = v2123 * v2087;
                float v2131 = mad((max(max(v2121, v2123), v2126)), -0.5f, 0.5f);
                v2134 = max(v2088, v2131);
                v2135 = (v2126 * v2086);
                v2136 = v2124;
                v2137 = v2127;
            }
            else
            {
                v2134 = v2088;
                v2135 = v2086;
                v2136 = v2089;
                v2137 = v2087;
            }
        }
        else
        {
            v2134 = v2088;
            v2135 = v2086;
            v2136 = v2089;
            v2137 = v2087;
        }
        float v2138 = -v2032;
        float v2140 = -v2031;
        float v2143 = -v2033;
        float v2144 = mad(v610, v2143, (mad(v608, v2140, (v609 * v2138))));
        uint v2148 = asuint((sqrt(abs(v2144))));
        bool v2149 = 0.0f > v2144;
        float v2151 = saturate(mad(v2143, v1877, (mad(v1875, v2140, (v1876 * v2138)))));
        float2 v2155 = asfloat(t2_2.Load2((280u + ((v24 >> 24u) & 12u))));
        float v2156 = v2155.x;
        uint v2158 = v2148 ^ 2147483648u;
        float v2161 = mad((asfloat((v2149 ? v2158 : v2148))), 0.5f, 0.5f);
        float4 v2162 = t2_12.SampleLevel(v841, float2(v2161, 1.0f), 0.0f);
        float v2163 = v2162.x;
        float v2164 = v2162.y;
        if (!(v2155.y > v2151))
        {
            v2192 = v1876;
            v2193 = v1875;
            v2194 = v1877;
        }
        else
        {
            float v2167 = -v2031;
            float v2168 = -v2033;
            float v2169 = mad(v2032, v2151, v1876);
            float v2170 = mad(v2033, v2151, v1877);
            float v2171 = mad(v2031, v2151, v1875);
            float v2176 = mad(v2170, v2170, (mad(v2171, v2171, (v2169 * v2169))));
            float v2177 = rsqrt(v2176);
            float v2178 = mad((v2156 * v2169), v2177, v2138);
            float v2180 = mad((v2156 * v2171), v2177, v2167);
            float v2182 = mad((v2156 * v2170), v2177, v2168);
            float v2184 = mad(v2182, v2182, (mad(v2180, v2180, (v2178 * v2178))));
            float v2186 = rsqrt((max(v2184, asfloat(0x00800000u))));
            v2192 = (v2178 * v2186);
            v2193 = (v2180 * v2186);
            v2194 = (v2182 * v2186);
        }
        float v2195 = -v2031;
        float v2196 = -v2033;
        float v2197 = v2192 - v884;
        float v2198 = v2193 - v885;
        float v2199 = v2194 - v886;
        float v2202 = mad(v2199, v2199, (mad(v2198, v2198, (v2197 * v2197))));
        float v2204 = rsqrt((max(v2202, asfloat(0x00800000u))));
        float v2205 = v2204 * v2197;
        float v2206 = v2138 - v884;
        float v2207 = v2204 * v2198;
        float v2208 = v2204 * v2199;
        float v2209 = v2195 - v885;
        float v2210 = v2196 - v886;
        float v2213 = mad(v2210, v2210, (mad(v2209, v2209, (v2206 * v2206))));
        float v2215 = rsqrt((max(v2213, asfloat(0x00800000u))));
        float v2219 = saturate(v2144);
        float v2225 = v609 * v2205;
        float v2227 = mad(v610, v2194, (mad(v608, v2193, (v609 * v2192))));
        float v2228 = mad(v2196, (v2215 * v2210), (mad((v2215 * v2209), v2195, ((v2215 * v2206) * v2138))));
        float v2229 = saturate(v2228);
        float v2233 = mad(v2194, v2208, (mad(v2193, v2207, (v2192 * v2205))));
        float v2235 = mad(v610, v2208, mad(v608, v2207, v2225));
        float v2236 = mad(v886, v2033, (mad(v885, v2031, ((-v884) * v2138))));
        bool v2237 = 0.0f < v2134;
        float v2239 = mad(v2134, (1.0f - v1342), v1342);
        float v2241 = max(asfloat(0x3a83126fu), (v2239 * v2239));
        float v2242 = v2237 ? v2241 : v1393;
        float v2245 = mad((-v2242), v2242, 1.0f);
        float v2247 = sqrt((mad(v1391, v2245, (v2242 * v2242))));
        float v2248 = v2237 ? v2247 : v1881;
        float v2249 = 1.0f - v1389;
        float v2250 = 1.0f - v2219;
        bool v2251 = 0.0f == v1387;
        float v2252 = v2249 * v2249;
        float v2253 = v2250 * v2250;
        float v2255 = v2253 * v2253;
        float v2256 = (v2252 * v2252) * v2249;
        float v2258 = v2255 * v2250;
        float v2260 = mad(v2229, v2229, (v2229 * v2229));
        float v2262 = v2260 * v2242;
        float v2264 = mad((v2258 * v2256), mad(v2260, v2242, -1.0f), mad(v2255, v2250, v2256));
        float v2265 = mad(v2242, 0.5f, -1.0f);
        bool v2266 = 0.0f < v1387;
        float v2267 = v2251 ? v2265 : -0.5f;
        float v2270 = mad(v2267, v2258, 1.0f) * mad(v2267, v2256, 1.0f);
        float v2272 = mad(asfloat(0xbddc2d7du), v2242, asfloat(0x3ea2f983u));
        float v2273 = v2272 * mad(v2264, v2262, v2270);
        if (v2266 && v1343)
        {
            float v2277 = asfloat(v1386);
            float v2278 = mad(v2277, v2277, 1.0f);
            float v2279 = v2277 + v2277;
            float v2280 = asfloat(0xbfb8aa3bu) * v1289;
            float v2281 = mad(asfloat(0xbf6ba0d0u), v2277, 1.0f);
            float v2282 = asfloat(0x3ea2f983u) * v1387;
            float v2283 = v2273 * v1385;
            float v2285 = asfloat(0xbfb8aa3bu) * v1274;
            float v2289 = log2(mad(v2279, v2236, v2278));
            float v2291 = (asfloat(0xbfb8aa3bu) * v1286) * v1879;
            float v2294 = (v2282 * v2281) * v2270;
            float v2298 = -1.0f + exp2((v2280 * v1879));
            float v2303 = mad((-1.0f + exp2((v2285 * v1879))), v1878, 1.0f);
            float v2305 = mad((mad((-v2277), v2277, 1.0f)), (1.0f / (exp2((1.5f * v2289)))), 2.0f);
            float v2306 = mad((-1.0f + exp2(v2291)), v1878, 1.0f);
            float v2307 = v2294 * v2305;
            v2313 = v2283;
            v2314 = (v2307 * mad(v2298, v1878, 1.0f));
            v2315 = (v2307 * v2306);
            v2316 = (v2307 * v2303);
        }
        else
        {
            v2313 = v2273;
            v2314 = 0.0f;
            v2315 = 0.0f;
            v2316 = 0.0f;
        }
        float v2318 = v2242 * v2242;
        float v2319 = mad(asfloat(0x3e59999au), v2136, (asfloat(0x3f372474u) * v2137));
        float v2320 = mad(asfloat(0x3d93a92au), v2135, v2319);
        float v2324 = mad((v2320 - v2135), v1864, v2135);
        float v2325 = mad((v2320 - v2137), v1864, v2137);
        float v2326 = mad((v2320 - v2136), v1864, v2136);
        float v2327 = saturate(v2227);
        float v2328 = saturate(v2233);
        float v2329 = saturate(v2235);
        float v2331 = v2248 * v2327;
        bool v2332 = !(0.0f < v812);
        float v2334 = v2242 * v2329;
        float v2337 = sqrt((mad((v2327 * v2327), v2245, v2318)));
        float v2338 = mad(v2334, v2334, (mad((-v2329), v2329, 1.0f)));
        float v2342 = (1.0f / mad(v2337, v1389, v2331)) * 0.5f;
        float v2343 = v2242 * (1.0f / v2338);
        bool v2344 = v2332 ? false : v561;
        float v2347 = mad(asfloat(0xbfe26b52u), (mad((-v2328), v2328, 1.0f)), 1.0f);
        float v2349 = sqrt(max(0.0f, v2347));
        float v2350 = v2344 ? v2349 : v2328;
        float v2352 = asfloat(0x3ea2f983u) * v2327;
        float v2353 = mad(3.0f, v2242, v2156);
        uint v2354 = asuint(v2353);
        float v2355 = v2318 * (asfloat(0x3a83126fu) + v2328);
        float v2358 = v2313 * v2163;
        float v2359 = v2315 * v2164;
        float v2360 = 1.0f / (mad((0.25f * v2156), v2353, v2355));
        float v2361 = v2355 * v2360;
        bool v2362 = v2355 == 0.0f;
        float v2365 = v2316 * v2164;
        float v2366 = v2314 * v2164;
        float v2369 = (((v2343 * v2343) * v2352) * v2342) * (v2362 ? 0.0f : v2361);
        float v2370 = 1.0f - v2350;
        float v2371 = v2369 * v2326;
        float v2372 = v2370 * v2370;
        float v2373 = v2369 * v2325;
        float v2375 = (v2372 * v2372) * v2370;
        float v2377 = mad(v2375, (v1880 - v1431), v1431);
        float v2378 = v2371 * v2377;
        float v2381 = mad(v2375, (v1880 - v1433), v1433);
        float v2384 = (mad(v2358, (1.0f - v2377), v2365)) * v2136;
        float v2385 = v2373 * v2381;
        float v2386 = asfloat(0x3da2f983u) * v2136;
        float v2389 = (mad(v2358, (1.0f - v2381), v2359)) * v2137;
        float v2390 = mad(v2375, (v1880 - v1432), v1432);
        float v2391 = asfloat(0x3da2f983u) * v2137;
        float v2394 = (mad(v2358, (1.0f - v2390), v2366)) * v2135;
        float v2396 = asfloat(0x3da2f983u) * v2135;
        v2400 = v2378;
        v2401 = ((v2369 * v2324) * v2390);
        v2402 = v2385;
        v2403 = v2394;
        v2404 = v2389;
        v2405 = v2396;
        v2406 = v2384;
        v2407 = v2386;
        v2408 = v2391;
        v2409 = v2354;
    }
    float4 v2412 = t2_21.Load(1024u);
    float v2415 = f16tof32(asuint(v2412.x));
    if (!(v170 <= v2415))
    {
        v5372 = v2400;
        v5373 = v2401;
        v5374 = v2402;
        v5375 = v2403;
        v5376 = v2404;
        v5377 = v2405;
        v5378 = v2406;
        v5379 = v2407;
        v5380 = v2408;
        v5381 = v2409;
        v5382 = v1386;
    }
    else
    {
        uint v2418 = uint(v11);
        uint v2419 = uint(v13);
        uint3 v2427 = t1_128.Load3((1296u + ((v24 & 3u) << 2u)));
        uint v2428 = v2427.x;
        uint v2429 = v2427.y;
        uint v2430 = v2427.z;
        uint v2435 = uint((4294966784.0f * (1.0f / float(v2430))));
        uint v2438 = (mulHigh(v2435, ((0u - v2430) * v2435)));
        uint v2439 = v2435 + v2438;
        uint v2441 = mulHigh(v2419, v2439);
        uint v2443 = mulHigh(v2418, v2439);
        uint v2446 = 1u + v2441;
        uint v2447 = 1u + v2443;
        uint v2448 = v2419 - (v2441 * v2430);
        uint v2449 = v2418 - (v2443 * v2430);
        bool v2450 = v2430 <= v2448;
        uint v2451 = v2448 - v2430;
        bool v2452 = v2430 <= v2449;
        uint v2453 = v2450 ? v2446 : v2441;
        uint v2454 = v2449 - v2430;
        uint v2456 = v2452 ? v2447 : v2443;
        uint v2457 = 1u + v2453;
        bool v2459 = v2430 <= (v2450 ? v2451 : v2448);
        uint v2460 = 1u + v2456;
        uint v2461 = v2459 ? v2457 : v2453;
        bool v2462 = v2430 <= (v2452 ? v2454 : v2449);
        uint v2464 = v2462 ? v2460 : v2456;
        float4 v2465 = t2_30.Load(int3(v2461, v2464, 0u));
        float v2466 = v2465.y;
        float v2467 = v170 * (1.0f / v2415);
        bool v2468 = v170 == 0.0f;
        uint v2472 = v2429 * v2464;
        float v2473 = 1024.0f * (saturate((v2468 ? 0.0f : v2467)));
        uint v2475 = (v2429 * v2461) * v2428;
        float4 v2477 = t2_21.Load((min(1023u, uint(v2473))));
        uint v2479 = asuint(v2477.x);
        uint v2481 = asuint(v2477.y);
        float v2485 = asfloat(t1_130.Load((52u + ((v24 >> 2u) & 12u))));
        float v2486 = v2485;
        float v2490 = max(min(v2466, v2486), (min(max(v2466, v2486), v2415)));
        float v2491 = float(v2429);
        float v2494 = v170 * (1.0f / v2490);
        float v2497 = v2491 * (saturate((v2468 ? 0.0f : v2494)));
        uint v2501 = (v2472 + (min((v2429 + 0xffffffffu), uint(v2497)))) + v2475;
        uint v2505 = (v2501 << 3u) + ((v2501 << 2u) + v2501);
        uint v2507 = WaveActiveMin((v679 ? v2479 : 0xffffffffu));
        uint v2509 = WaveActiveMax((v679 ? v2481 : 0u));
        float4 v2511 = t2_16.Load(min(v2505, 134217727u));
        uint v2513 = asuint(v2511.x);
        uint v2514 = v2509 >> 5u;
        uint v2515 = v2507 >> 5u;
        bool v2516 = v2515 <= v2514;
        bool v2517 = 0u != v2513;
        if (v2517 && v2516)
        {
            float v2521 = 1.0f - v1389;
            float v2522 = asfloat(0xbfb8aa3bu) * v1274;
            float v2523 = asfloat(0xbfb8aa3bu) * v1286;
            float v2524 = asfloat(0xbfb8aa3bu) * v1289;
            float v2525 = v2521 * v2521;
            float v2526 = 1.0f - v872;
            float v2527 = asfloat(0x3ea2f983u) * v1387;
            float v2528 = asfloat(v1386);
            bool v2530 = !(0.0f < v812);
            float v2531 = v2525 * v2525;
            bool v2532 = 0.0f < v1387;
            float v2533 = v2527 * (mad(asfloat(0xbf6ba0d0u), v2528, 1.0f));
            bool v2534 = 0.0f != v1387;
            float v2535 = v2524 * v1879;
            float v2536 = v2523 * v1879;
            float v2537 = v2522 * v1879;
            float v2538 = v1880 - v1432;
            float v2539 = v1880 - v1433;
            float v2540 = v1880 - v1431;
            float v2541 = v2528 + v2528;
            float v2542 = mad(v2528, v2528, 1.0f);
            float v2544 = mad((-v2528), v2528, 1.0f);
            float v2545 = asfloat(0xbfb8aa3bu) * v1186;
            float v2546 = asfloat(0xbfb8aa3bu) * v1187;
            float v2547 = asfloat(0xbfb8aa3bu) * v1188;
            float v2548 = 1.0f - v1342;
            uint v2549 = 1u + v2505;
            float v2550 = v2531 * v2521;
            uint v2552 = (1u - v2507) + v2509;
            v2554 = 0u;
            v2555 = v2400;
            v2556 = v2401;
            v2557 = v2402;
            v2558 = v2403;
            v2559 = v2404;
            v2560 = v2405;
            v2561 = v2406;
            v2562 = v2407;
            v2563 = v2408;
            v2564 = v2515;
            [loop] while (true)
            {
                if (0u != ((1u << (v2564 & 31u)) & v2513))
                {
                    float4 v2573 = t2_16.Load((min((v2564 + v2549), 134217727u)));
                    v2577 = asuint(v2573.x);
                }
                else
                {
                    v2577 = 0u;
                }
                uint v2579 = WaveActiveBitOr((v679 ? v2577 : 0u));
                uint v2582 = uint(min(int(31u), int((v2507 - (v2564 << 5u)))));
                uint v2583 = uint(max(0, int(v2582)));
                uint v2585 = uint(min(int(v2552), int((32u - v2583))));
                uint v2590 = ((1u << (v2585 & 31u)) - 1u) << (v2583 & 31u);
                bool v2591 = v2585 != 32u;
                uint v2593 = (v2591 ? v2590 : 0xffffffffu) & v2579;
                if (v2593 == 0u)
                {
                    v5353 = v2555;
                    v5354 = v2556;
                    v5355 = v2557;
                    v5356 = v2558;
                    v5357 = v2559;
                    v5358 = v2560;
                    v5359 = v2561;
                    v5360 = v2562;
                    v5361 = v2563;
                }
                else
                {
                    v2597 = 0u;
                    v2598 = v2593;
                    v2599 = v2555;
                    v2600 = v2556;
                    v2601 = v2557;
                    v2602 = v2558;
                    v2603 = v2559;
                    v2604 = v2560;
                    v2605 = v2561;
                    v2606 = v2562;
                    v2607 = v2563;
                    [loop] while (true)
                    {
                        // Visit the set bits in wave order.
                        uint v2608 = firstbitlow(v2598);
                        uint v2610 = 1u << (v2608 & 31u);
                        if (0u != (v2610 & v2577))
                        {
                            uint v2616 = v2608 + (v2564 << 5u);
                            uint v2617 = v2616 << 9u;
                            uint v2619 = v24 >> 28u;
                            uint v2620 = v2619 & 12u;
                            uint v2622 = min((v2617 | 64u), (0x7fffffc0u - v2620));
                            uint4 v2624 = t2_0.Load4((v2622 + v2620));
                            uint v2625 = v2624.x;
                            uint v2626 = v2624.y;
                            uint v2627 = v2624.z;
                            uint v2628 = v2624.w;
                            float v2631 = asfloat(0x3b808081u) * (float((v2628 >> 24u)));
                            if (0.0f >= v2631)
                            {
                                v2647 = v1393;
                                v2648 = v1881;
                                v2649 = v1400;
                                v2650 = v1342;
                            }
                            else
                            {
                                float v2634 = mad(v2631, v2548, v1342);
                                float v2636 = max(asfloat(0x3a83126fu), (v2634 * v2634));
                                float v2640 = mad(v1391, (mad((-v2636), v2636, 1.0f)), (v2636 * v2636));
                                float v2643 = asfloat(0x3f8b2164u) * (asfloat(0xbda3d70au) + v2634);
                                v2647 = v2636;
                                v2648 = sqrt(v2640);
                                v2649 = saturate(v2643);
                                v2650 = v2634;
                            }
                            uint v2651 = v2619 & 12u;
                            uint v2652 = v2617 + v2651;
                            uint v2653 = min(v2652, 0x7fffffc0u);
                            // A record starts at a multiple of 512 plus a 0..12 byte bias.
                            // A clamped scalar and a clamped vector differ at the address ceiling.
                            float4 lightPosition = asfloat(t2_0.Load4(v2653));
                            float3 v2654 = lightPosition.xyz;
                            float v2655 = v2654.x;
                            float v2656 = v2654.y;
                            float v2657 = v2654.z;
                            uint v2660 = min(((v2617 + 16u) + v2651), 0x7fffffc0u);
                            uint4 lightHeader = t2_0.Load4(v2660);
                            uint lightType = v2660 == 0x7fffffc0u ? lightHeader.x : lightHeader.z;
                            uint3 v2661 = lightHeader.xyz;
                            uint v2662 = v2661.y;
                            uint v2663 = v2661.z;
                            uint v2666 = min(((v2617 + 32u) + v2651), 0x7fffffc0u);
                            uint4 v2667 = t2_0.Load4(v2666);
                            uint v2668 = v2667.x;
                            uint v2669 = v2667.y;
                            uint v2670 = v2667.z;
                            uint v2671 = v2667.w;
                            float v2673 = f16tof32((v2662 >> 16u));
                            float v2674 = v2673 * v2673;
                            float v2675 = v2656 - v854;
                            float v2676 = v2655 - v862;
                            float v2677 = v2657 - v698;
                            bool v2679 = (33685504u & v2663) != 0u;
                            float v2680 = f16tof32(v2662);
                            float v2683 = f16tof32(v2663);
                            float v2684 = mad(v2683, v2683, mad(v2680, v2680, v2674));
                            float v2685 = mad(v2676, v2676, (v2675 * v2675));
                            float v2687 = rsqrt((max(v2684, asfloat(0x00800000u))));
                            float v2689 = f16tof32((v2668 >> 16u));
                            float v2691 = f16tof32(v2668);
                            float v2692 = mad(v2691, v2691, (v2689 * v2689));
                            float v2693 = v2687 * v2680;
                            float v2694 = v2687 * v2673;
                            float v2695 = v2687 * v2683;
                            float v2696 = f16tof32(v2669);
                            float v2698 = max(mad(v2696, v2696, v2692), asfloat(0x00800000u));
                            float v2699 = rsqrt(v2698);
                            float v2700 = v2699 * v2689;
                            float v2701 = v2699 * v2696;
                            float v2702 = v2699 * v2691;
                            if (v2679)
                            {
                                v2773 = 0.0f;
                            }
                            else
                            {
                                uint v2708 = lightType;
                                bool v2710 = (16777216u & v2708) == 0u;
                                bool v2713 = 1u == ((v2708 >> 20u) & 0x1u);
                                float v2714 = v2713 ? v872 : 1.0f;
                                bool v2715 = 1u == ((v2708 >> 21u) & 0x1u);
                                float v2716 = v2526 * v2714;
                                float v2717 = v2715 ? v2716 : v2714;
                                if (v2710)
                                {
                                    v2773 = v2717;
                                }
                                else
                                {
                                    uint v2721 = min(((v2617 + 60u) + v2651), 0x7fffffc0u);
                                    uint v2722 = t2_0.Load(v2721);
                                    uint v2723 = v2722;
                                    if (v2723 < 16777216u)
                                    {
                                        v2761 = 1.0f;
                                    }
                                    else
                                    {
                                        uint v2726 = v2723 >> 24u;
                                        v2728 = 0u;
                                        v2729 = 0u;
                                        v2730 = 1.0f;
                                        [loop] while (true)
                                        {
                                            float v2731 = -v2675;
                                            float v2732 = -v2676;
                                            float v2733 = -v2677;
                                            uint v2735 = v2729 + 1u;
                                            bool v2739 = v2735 >= v2726;
                                            uint v2741 = min((v2617 + (((v2729 << 5u) | 16u) + 144u)), (0x7fffffc0u - v2651));
                                            float4 v2743 = asfloat(t2_0.Load4((v2741 + v2651)));
                                            float v2750 = mad(v2733, v2743.z, (mad(v2732, v2743.x, (v2731 * v2743.y))));
                                            float v2752 = saturate((v2750 + v2743.w));
                                            v2754 = (v2752 * v2752) * v2730;
                                            uint v2755 = v2728 + 1u;
                                            bool v2756 = v2755 >= 128u;
                                            if (v2739 || v2756)
                                            {
                                                break;
                                            }
                                            else
                                            {
                                                v2728 = v2755;
                                                v2729 = v2735;
                                                v2730 = v2754;
                                                continue;
                                            }
                                        }
                                        v2761 = v2754;
                                    }
                                    float v2762 = 1.0f - v2761;
                                    bool v2767 = 1u == ((lightType >> 27u) & 0x1u);
                                    v2773 = ((v2767 ? v2762 : v2761) * v2717);
                                }
                            }
                            bool v2774 = 0.0f < v2773;
                            bool v2775 = 0.0f > v2773;
                            if (v2774 || v2775)
                            {
                                float v2779 = mad(v2677, v2677, v2685);
                                float v2781 = rsqrt((max(v2779, asfloat(0x00800000u))));
                                float v2782 = v2781 * v2676;
                                float v2783 = v2781 * v2677;
                                float v2784 = v2781 * v2675;
                                uint v2789 = (lightHeader.x >> 9u) & 0x1ffu;
                                uint attenuationAddress = min(v2652 + 96u, 0x7fffffc0u);
                                uint2 attenuation = t2_0.Load2(attenuationAddress);
                                if (511u != v2789)
                                {
                                    uint v2801 = v2789 * 136u;
                                    float v2802 = asfloat(0x3bbf4590u) * (v1533 + float(uint(v11)));
                                    float v2805 = mad(asfloat(0x3d897143u), (v1533 + float(uint(v13))), v2802);
                                    float v2806 = mad(v610, v2783, (mad(v608, v2782, (v609 * v2784))));
                                    float v2807 = frac(v2805);
                                    bool v2808 = v2807 >= 1.0f;
                                    bool v2810 = 0.0f >= v2806;
                                    float v2811 = asfloat(0x4253ee82u) * (v2808 ? asfloat(0x3f7fffffu) : v2807);
                                    uint v2813 = (v24 >> 26u) & 12u;
                                    uint v2814 = v2801 + v2813;
                                    uint2 shadowHeader = t2_1.Load2(v2814);
                                    uint v2816 = shadowHeader.x;
                                    float3 shadowParams = asfloat(t2_1.Load3(v2814 + 92u));
                                    float v2819 = shadowParams.y;
                                    float v2820 = frac(v2811);
                                    bool v2821 = v2820 >= 1.0f;
                                    float v2822 = v2821 ? asfloat(0x3f7fffffu) : v2820;
                                    bool v2823 = v2810 && v1343;
                                    float v2825 = v2822 - trunc(v2822);
                                    float v2828 = (v2825 - round(v2825)) * asfloat(0x40c90fdbu);
                                    float v2829 = sin(v2828);
                                    float v2832 = cos(v2828);
                                    if ((v2816 & 3u) == 3u)
                                    {
                                        float v3054 = mad(v2819, v2829, 0.5f);
                                        float v3055 = v2819 * v2832;
                                        float4 row3057 = asfloat(t2_1.Load4(((v2801 + 48u) + v2813)));
                                        float2 v3057 = row3057.xy;
                                        float v3058 = v3057.x;
                                        float v3059 = v3057.y;
                                        float2 v3062 = row3057.zw;
                                        float v3064 = v3062.y;
                                        float3 v3068 = asfloat(t2_2.Load3((220u + ((v24 >> 24u) & 12u))));
                                        float4 row3074 = asfloat(t2_1.Load4(((v2801 + 16u) + v2813)));
                                        float2 v3074 = row3074.xy;
                                        float v3075 = v3074.x;
                                        float2 v3079 = row3074.zw;
                                        float v3080 = v3079.x;
                                        float v3081 = v3079.y;
                                        float4 row3084 = asfloat(t2_1.Load4(((v2801 + 32u) + v2813)));
                                        float2 v3084 = row3084.xy;
                                        float v3086 = v3084.y;
                                        float2 v3089 = row3084.zw;
                                        uint v3097 = shadowHeader.y;
                                        float v3100 = v3068.y + (v3062.x + v854);
                                        float v3101 = v3068.x + (v3059 + v862);
                                        float v3103 = v3068.z + (v3064 + v698);
                                        float v3104 = float((((v2816 >> 16u) & 0xffu) << 7u));
                                        float v3107 = v3084.x * v3100;
                                        float v3108 = v3074.y * v3100;
                                        float v3110 = mad(v3101, v3101, (v3100 * v3100));
                                        float v3113 = mad(v3058, v3103, (mad(v3089.x, v3101, (v3089.y * v3100))));
                                        float v3116 = shadowParams.x;
                                        float v3119 = shadowParams.z;
                                        float v3122 = 1.0f / v3113;
                                        float v3124 = 1.0f / v3104;
                                        float v3125 = sqrt(mad(v3103, v3103, v3110));
                                        float v3126 = mad(v3086, v3103, mad(v3081, v3101, v3107));
                                        float v3128 = mad(v3080, v3103, mad(v3075, v3101, v3108));
                                        float v3130 = float((((v2816 >> 8u) & 0xffu) << 7u));
                                        float v3131 = v3126 * v3122;
                                        bool v3132 = v3126 == 0.0f;
                                        float v3133 = v3132 ? 0.0f : v3131;
                                        float v3134 = v3128 * v3122;
                                        bool v3135 = v3128 == 0.0f;
                                        float v3136 = v3135 ? 0.0f : v3134;
                                        float v3138 = v3125 - (v2823 ? asfloat(0x3d99999au) : 0.0f);
                                        float v3139 = v3130 * v3124;
                                        bool v3140 = v3130 == 0.0f;
                                        float v3142 = mad(v3133, 0.5f, 0.5f);
                                        float v3143 = mad(-0.5f, v3136, v3054);
                                        float v3144 = mad(v3055, (v3140 ? 0.0f : v3139), v3142);
                                        uint v3148 = min((v3097 & 134217727u), 606782u);
                                        Texture2D<float4> v3150 = ResourceDescriptorHeap[v3148];
                                        float4 v3151 = v3150.SampleCmpLevelZero(smp1, float2(v3143, v3144), (mad(v3116, v3138, (-v3119)))).xxxx;
                                        v3154 = v3151.x;
                                    }
                                    else
                                    {
                                        float v2837 = shadowParams.z;
                                        float4 row2840 = asfloat(t2_1.Load4(((v2801 + 48u) + v2813)));
                                        float2 v2840 = row2840.xy;
                                        float v2841 = v2840.x;
                                        float2 v2845 = row2840.zw;
                                        float3 v2851 = asfloat(t2_2.Load3((220u + ((v24 >> 24u) & 12u))));
                                        float4 row2857 = asfloat(t2_1.Load4(((v2801 + 16u) + v2813)));
                                        float2 v2857 = row2857.xy;
                                        float2 v2862 = row2857.zw;
                                        float4 row2867 = asfloat(t2_1.Load4(((v2801 + 32u) + v2813)));
                                        float2 v2867 = row2867.xy;
                                        float2 v2872 = row2867.zw;
                                        float v2880 = v2851.y + (v2845.x + v854);
                                        float v2881 = v2851.x + (v2840.y + v862);
                                        float v2882 = v2851.z + (v2845.y + v698);
                                        float v2883 = v2857.y * v2880;
                                        float v2884 = v2867.x * v2880;
                                        float v2885 = v2872.y * v2880;
                                        float v2888 = shadowParams.x;
                                        uint v2891 = shadowHeader.y;
                                        float v2895 = mad(v2862.x, v2882, mad(v2857.x, v2881, v2883));
                                        float v2896 = mad(v2867.y, v2882, mad(v2862.y, v2881, v2884));
                                        float v2897 = mad(v2841, v2882, mad(v2872.x, v2881, v2885));
                                        float v2900 = mad(v2897, v2897, (mad(v2896, v2896, (v2895 * v2895))));
                                        float v2902 = rsqrt((max(v2900, asfloat(0x00800000u))));
                                        float v2903 = sqrt(v2900);
                                        float v2905 = (-v2895) * v2902;
                                        uint v2906 = asuint(v2905);
                                        float v2908 = (-v2896) * v2902;
                                        uint v2909 = asuint(v2908);
                                        float v2911 = (-v2897) * v2902;
                                        float v2913 = v2903 - (v2823 ? asfloat(0x3d99999au) : 0.0f);
                                        float v2914 = abs(v2911);
                                        bool v2916 = v2914 < abs(v2905);
                                        bool v2918 = v2914 < abs(v2908);
                                        uint v2920 = 1065353216u | (2147483648u & v2906);
                                        uint v2922 = 1065353216u | (2147483648u & v2909);
                                        float v2924 = mad(v2888, v2913, (-v2837));
                                        bool v2925 = v2918 || v2916;
                                        if (v2925)
                                        {
                                            uint v2928 = asuint(v2911);
                                            bool v2930 = 0.0f == v2905;
                                            bool v2932 = 0.0f == v2908;
                                            float v2934 = asfloat((2147483647u & v2909));
                                            bool v2936 = v2934 < asfloat((2147483647u & v2906));
                                            bool v2938 = v2934 < (asfloat((2147483647u & v2928)));
                                            bool v2939 = v2938 || v2936;
                                            uint v2943 = asuint((0.0f - (asfloat((v2930 ? 0u : v2920)))));
                                            bool v2944 = !v2939;
                                            bool v2945 = v2944 && v2932;
                                            bool v2946 = v2945 || v2939;
                                            float v2949 = asfloat((v2946 ? 0u : v2922));
                                            float v2950 = 0.0f - v2949;
                                            v2954 = (asuint((v2939 ? v2949 : v2950)));
                                            v2955 = (v2939 ? v2943 : 0u);
                                        }
                                        else
                                        {
                                            v2954 = v2922;
                                            v2955 = v2920;
                                        }
                                        float v2961 = ((saturate(abs(v2806))) + -1.0f) * 0.5f;
                                        bool v2962 = ((v2816 >> 6u) & 0x1u) != 0u;
                                        uint v2964 = 1065353216u | (2147483648u & asuint(v2911));
                                        bool v2966 = abs(v2911) > 0.0f;
                                        uint v2967 = v2925 ? v2955 : 0u;
                                        uint v2968 = v2966 ? v2964 : 0u;
                                        float v2970 = asfloat((v2925 ? v2954 : v2968));
                                        float v2971 = 0.0f - v2970;
                                        float v2972 = v2925 ? v2970 : v2971;
                                        float v2973 = asfloat(v2967);
                                        float v2975 = v2973 * v2908;
                                        float v2977 = mad(v2972, v2911, (-(v2973 * v2905)));
                                        float v2978 = v2908 * v2972;
                                        float v2981 = mad(v2978, v2978, (mad(v2975, v2975, (v2977 * v2977))));
                                        float v2983 = rsqrt((max(v2981, asfloat(0x00800000u))));
                                        float v2985 = v2983 * (-v2978);
                                        float v2986 = v2983 * v2975;
                                        float v2987 = v2977 * v2983;
                                        float v2989 = asfloat(0x3fcccccdu) * abs(v2819);
                                        float v2990 = v2985 * v2908;
                                        float v2991 = v2986 * v2911;
                                        float v2993 = v2989 * v2829;
                                        float v2994 = v2989 * v2832;
                                        float v3004 = mad(v2993, (mad(v2986, v2908, (-(v2987 * v2905)))), v2911);
                                        float v3005 = mad(v2993, v2993, (v2994 * v2994));
                                        float v3006 = mad(v2994, v2986, mad(v2993, (mad(v2987, v2911, (-v2990))), v2905));
                                        float v3007 = mad(v2994, v2987, mad(v2993, (mad(v2985, v2905, (-v2991))), v2908));
                                        float v3008 = mad(v2994, v2985, v3004);
                                        uint v3009 = v2962 ? 1u : 0u;
                                        float v3010 = sqrt(v3005);
                                        float v3011 = abs(v3006);
                                        float v3012 = abs(v3007);
                                        float v3013 = abs(v3008);
                                        bool v3014 = v3013 >= v3011;
                                        bool v3015 = v3013 >= v3012;
                                        bool v3016 = v3014 && v3015;
                                        bool v3017 = v3012 >= v3011;
                                        float v3018 = v3017 ? v3007 : v3006;
                                        float v3020 = (v3016 ? v3008 : v3018) * 2.0f;
                                        bool v3021 = v3008 < 0.0f;
                                        bool v3022 = v3007 < 0.0f;
                                        bool v3023 = v3006 < 0.0f;
                                        uint v3024 = v3021 ? 5u : 4u;
                                        uint v3025 = v3022 ? 3u : 2u;
                                        uint v3026 = v3023 ? 1u : 0u;
                                        uint v3027 = v3017 ? v3025 : v3026;
                                        uint v3028 = v3016 ? v3024 : v3027;
                                        float v3029 = -v3006;
                                        float v3030 = -v3008;
                                        float v3031 = v3021 ? v3029 : v3006;
                                        float v3032 = v3023 ? v3008 : v3030;
                                        float v3033 = v3017 ? v3006 : v3032;
                                        float v3034 = v3016 ? v3031 : v3033;
                                        float v3035 = -v3007;
                                        float v3036 = v3022 ? v3030 : v3008;
                                        float v3037 = v3017 ? v3036 : v3035;
                                        float v3040 = 1.0f / abs(v3020);
                                        float v3041 = mad(v2961, v3010, v2924);
                                        float v3043 = mad(v3040, v3034, 0.5f);
                                        float v3044 = mad(v3040, (v3016 ? v3035 : v3037), 0.5f);
                                        float v3045 = float((v3028 >> v3009));
                                        uint v3047 = min((v2891 & 134217727u), 606782u);
                                        Texture2DArray<float4> v3049 = ResourceDescriptorHeap[v3047];
                                        float4 v3050 = v3049.SampleCmpLevelZero(smp1, float3(v3043, v3044, v3045), v3041).xxxx;
                                        v3154 = v3050.x;
                                    }
                                    float v3164 = mad((asfloat(0x3b808081u) * (-1.0f + v3154)), (float((attenuation.x >> 24u))), 1.0f);
                                    v3166 = v3164;
                                }
                                else
                                {
                                    v3166 = 1.0f;
                                }
                                float v3177 = asfloat(attenuationAddress == 0x7fffffc0u ? attenuation.x : attenuation.y);
                                float v3178 = v3177;
                                float v3181 = mad((asfloat(0x3b808081u) * (-1.0f + v3166)), (float((attenuation.x >> 24u))), 1.0f);
                                float v3182 = v3181 * v2773;
                                if (abs(v3182) > 0.0f)
                                {
                                    float v3187 = f16tof32(v2671);
                                    uint v3188 = v2663 >> 30u;
                                    uint v3190 = v2617 + 80u;
                                    bool v3191 = 1u != v3188;
                                    uint v3193 = min(((v2617 + 48u) + v2651), 0x7fffffc0u);
                                    float4 v3194 = asfloat(t2_0.Load4(v3193));
                                    float v3195 = v3194.x;
                                    float v3196 = v3194.y;
                                    float v3197 = v3194.z;
                                    float v3198 = v3194.w;
                                    float4 v3201 = asfloat(t2_0.Load4((min((v3190 + v2651), 0x7fffffc0u))));
                                    float v3202 = v3201.x;
                                    float v3203 = v3201.y;
                                    float v3204 = v3201.z;
                                    float v3205 = v3201.w;
                                    uint v3208 = min(((v2617 + 112u) + v2651), 0x7fffffc0u);
                                    uint3 v3209 = t2_0.Load3(v3208);
                                    uint v3210 = v3209.x;
                                    uint v3211 = v3209.y;
                                    uint v3212 = v3209.z;
                                    uint v3215 = lightHeader.x;
                                    if (v3191)
                                    {
                                        v3232 = v2649;
                                    }
                                    else
                                    {
                                        float v3217 = sqrt(v2649);
                                        uint v3222 = t1_128.Load((2044u + ((v24 & 3u) << 2u)));
                                        uint v3223 = v3222;
                                        float v3227 = mad((f16tof32((v3223 >> 16u))), v3187, f16tof32(v3223));
                                        v3232 = (mad((v2649 - v3217), saturate(v3227), v3217));
                                    }
                                    float v3234 = v2695 * v2700;
                                    float v3235 = v2693 * v2701;
                                    float v3236 = v2702 * v2694;
                                    float v3237 = mad(v2693, v2676, (v2675 * v2694));
                                    uint v3238 = asuint(v3195);
                                    float v3239 = -v3234;
                                    float v3240 = -v3235;
                                    float v3241 = -v3236;
                                    float v3242 = f16tof32(v2671);
                                    float v3243 = mad(v2695, v2677, v3237);
                                    uint v3244 = asuint(v3202);
                                    uint v3245 = v3238 & 16777215u;
                                    uint v3246 = v2628 & 16777215u;
                                    uint v3247 = v3211 >> 16u;
                                    uint v3248 = (v3215 >> 18u) & 0xfu;
                                    uint v3249 = v3212 >> 16u;
                                    float v3250 = mad(v2701, v2694, v3239);
                                    float v3251 = mad(v2702, v2695, v3240);
                                    float v3252 = mad(v2700, v2693, v3241);
                                    uint v3253 = asuint(v3198);
                                    bool v3254 = v3245 != 0u;
                                    bool v3255 = v3246 != 0u;
                                    float v3256 = f16tof32(v3211);
                                    float v3257 = float(v3248);
                                    float v3258 = f16tof32(v3247);
                                    float v3259 = f16tof32(v3212);
                                    bool v3260 = 1u == v3188;
                                    float v3261 = f16tof32(v3249);
                                    float v3263 = v3257 * v3232;
                                    float v3264 = f16tof32(v3253);
                                    float v3266 = mad(v610, v2783, (mad(v608, v2782, (v609 * v2784))));
                                    uint v3267 = min(v3245, 606782u);
                                    uint v3268 = min(v3246, 606782u);
                                    Texture2D<float4> v3271 = ResourceDescriptorHeap[v3267];
                                    Texture2D<float4> v3272 = ResourceDescriptorHeap[v3268];
                                    if (v3260)
                                    {
                                        float v4652 = v3242 * v3242;
                                        float v4653 = 0.0f - v3243;
                                        uint v4654 = asuint(v3205);
                                        float4 v4659 = lightPosition;
                                        float v4660 = v4659.x;
                                        float v4661 = v4659.y;
                                        float v4662 = v4659.z;
                                        uint v4664 = asuint(v4659.w);
                                        uint v4669 = lightHeader.w;
                                        float v4671 = float((v2625 >> 24u));
                                        uint v4674 = asuint((sqrt(abs(v3266))));
                                        float v4675 = asfloat(0x3b808081u) * v4671;
                                        bool v4676 = 0.0f > v3266;
                                        float v4678 = mad(v2694, v3243, (-v2675));
                                        float v4680 = mad(v2693, v3243, (-v2676));
                                        float v4681 = -v2695;
                                        float v4683 = mad(v2695, v3243, (-v2677));
                                        float v4686 = f16tof32((v2626 >> 16u));
                                        float v4687 = f16tof32(v2626) - v4686;
                                        uint v4689 = v4674 ^ 2147483648u;
                                        uint v4690 = v4676 ? v4689 : v4674;
                                        float v4691 = mad(v4680, v4680, (v4678 * v4678));
                                        float v4692 = mad(v4675, v2694, v4661);
                                        float v4693 = mad(v4675, v2693, v4660);
                                        float v4694 = mad(v4675, v2695, v4662);
                                        float v4696 = mad(asfloat(v4690), 0.5f, 0.5f);
                                        float v4697 = mad(v4683, v4683, v4691);
                                        float v4698 = v4692 - v854;
                                        float v4699 = v4693 - v862;
                                        float v4700 = v4694 - v698;
                                        float v4701 = v854 - v4692;
                                        float v4702 = sqrt(v4697);
                                        float v4705 = mad(v4700, v4700, (mad(v4699, v4699, (v4698 * v4698))));
                                        float v4708 = v4652 * (1.0f / (v4705 + v4652));
                                        bool v4709 = v4652 == 0.0f;
                                        float v4710 = v4709 ? 0.0f : v4708;
                                        float v4712 = mad(asfloat(0x3c257eb5u), rsqrt(v4710), asfloat(0xbc257eb5u));
                                        uint v4716 = (v24 >> 22u) & 12u;
                                        uint v4718 = min((v2616 << 3u), (0x7fffffc0u - v4716));
                                        float v4720 = asfloat(t2_3.Load((v4718 + v4716)));
                                        float4 v4723 = t2_12.SampleLevel(v841, float2(v4696, sqrt(saturate(v4712))), 0.0f);
                                        float v4724 = v4723.x;
                                        float v4725 = v4723.y;
                                        float v4729 = v2694 * v2784;
                                        float v4730 = max(0.0f, (v4653 - (f16tof32((v4654 >> 16u)))));
                                        float v4733 = mad(v2693, (-v2782), (-v4729));
                                        float v4735 = f16tof32(v4664) * v2779;
                                        bool v4736 = v4720 >= v4653;
                                        float v4737 = mad(asfloat(0xbb808081u), v4671, v4653);
                                        float v4740 = saturate((v4730 * f16tof32(v4654)));
                                        float v4745 = saturate((mad((-v4735), v4735, 1.0f)));
                                        float v4746 = v4740 * v4740;
                                        float v4750 = mad((saturate(mad(v4681, v2783, v4733))), f16tof32(v4669), (f16tof32((v4669 >> 16u))));
                                        float v4751 = saturate(v4750);
                                        float v4752 = mad(v4740, -2.0f, 3.0f);
                                        float v4753 = v4745 * v4745;
                                        float v4754 = v4746 * v4687;
                                        float v4757 = -v4751;
                                        float v4760 = saturate(mad(v3264, v2779, v3197));
                                        float v4762 = v4753 * ((v4736 ? 1.0f : 0.0f) * v3182);
                                        float v4763 = v4751 * v4751;
                                        float v4764 = mad(v4757, v4751, mad(v4757, v4751, 3.0f));
                                        float v4766 = saturate((mad(v4754, v4752, v4686) * v4702));
                                        float v4770 = v698 - v4694;
                                        float v4772 = mad((v4763 * v4763), v4764, mad(v4751, v4757, v4751));
                                        float v4773 = mad(v4766, -2.0f, 3.0f);
                                        float v4775 = v862 - v4693;
                                        float v4779 = (((v4762 * v4760) * v4751) * v4772) * (mad((-(v4766 * v4766)), v4773, 1.0f));
                                        float v4781 = (v3204 * v4710) * v4779;
                                        if (v1343)
                                        {
                                            float v4786 = mad(v2695, v886, (mad(v2693, v885, (v884 * v2694))));
                                            float v4787 = mad(asfloat(0x3f8ccccdu), v4786, asfloat(0x3e4ccccdu));
                                            float v4790 = -(asfloat(0x3a83126fu) + saturate(v4787));
                                            float v4791 = mad(v2694, v4790, v884);
                                            float v4792 = mad(v2693, v4790, v885);
                                            float v4793 = mad(v2695, v4790, v886);
                                            float v4796 = mad(v2695, v4793, (mad(v2693, v4792, (v4791 * v2694))));
                                            float v4798 = v4737 * (1.0f / v4796);
                                            bool v4799 = v4737 == 0.0f;
                                            float v4800 = v4799 ? 0.0f : v4798;
                                            float v4801 = mad(v4791, v4800, v4701);
                                            float v4802 = mad(v4792, v4800, v4775);
                                            float v4803 = mad(v4793, v4800, v4770);
                                            float v4806 = mad(v4803, v4803, (mad(v4802, v4802, (v4801 * v4801))));
                                            float v4809 = saturate((rsqrt(v4806) * v3242));
                                            float v4810 = mad(v4801, v4809, v4698);
                                            float v4811 = mad(v4802, v4809, v4699);
                                            float v4812 = mad(v4803, v4809, v4700);
                                            float v4815 = mad(v4812, v4812, (mad(v4811, v4811, (v4810 * v4810))));
                                            bool v4816 = asfloat(0x38d1b717u) < v4815;
                                            float v4818 = rsqrt((max(v4815, asfloat(0x00800000u))));
                                            float v4819 = v4818 * v4811;
                                            float v4821 = v4818 * v4810;
                                            float v4823 = v4818 * v4812;
                                            v4826 = (v4816 ? v4823 : v2783);
                                            v4827 = (v4816 ? v4819 : v2782);
                                            v4828 = (v4816 ? v4821 : v2784);
                                        }
                                        else
                                        {
                                            v4826 = v2783;
                                            v4827 = v2782;
                                            v4828 = v2784;
                                        }
                                        float v4833 = mad(v1877, v2695, (mad(v2693, v1875, (v1876 * v2694))));
                                        float v4835 = mad(v2695, v4700, (mad(v2693, v4699, (v4698 * v2694))));
                                        float v4837 = -(asfloat(0x3a83126fu) + saturate(v4833));
                                        float v4838 = mad(v2694, v4837, v1876);
                                        float v4839 = mad(v2693, v4837, v1875);
                                        float v4840 = mad(v2695, v4837, v1877);
                                        float v4843 = mad(v2695, v4840, (mad(v2693, v4839, (v4838 * v2694))));
                                        float v4845 = v4835 * (1.0f / v4843);
                                        bool v4846 = v4835 == 0.0f;
                                        float v4847 = v4846 ? 0.0f : v4845;
                                        float v4848 = mad(v4838, v4847, v4701);
                                        float v4849 = mad(v4840, v4847, v4770);
                                        float v4850 = mad(v4839, v4847, v4775);
                                        float v4853 = mad(v4849, v4849, (mad(v4850, v4850, (v4848 * v4848))));
                                        float v4856 = saturate((rsqrt(v4853) * v3242));
                                        float v4857 = mad(v4856, v4848, v4698);
                                        float v4858 = mad(v4856, v4850, v4699);
                                        float v4859 = mad(v4856, v4849, v4700);
                                        float v4862 = mad(v4859, v4859, (mad(v4858, v4858, (v4857 * v4857))));
                                        float v4864 = rsqrt((asfloat(0x358637bdu) + v4862));
                                        float v4865 = v4858 * v4864;
                                        bool v4866 = v4858 == 0.0f;
                                        float v4867 = v4866 ? 0.0f : v4865;
                                        float v4868 = v4859 * v4864;
                                        bool v4869 = v4859 == 0.0f;
                                        float v4870 = v4869 ? 0.0f : v4868;
                                        float v4872 = v4857 * v4864;
                                        bool v4873 = v4857 == 0.0f;
                                        float v4874 = v4873 ? 0.0f : v4872;
                                        float v4875 = (v4864 * v4864) * v4779;
                                        if (v3254)
                                        {
                                            float v4881 = f16tof32(v3210) * 0.5f;
                                            float v4885 = mad(v2695, v2783, mad(v2693, v2782, v4729));
                                            float v4886 = mad(v2701, v2783, mad(v2702, v2782, (v2700 * v2784)));
                                            float v4887 = mad(v3252, v2783, mad(v3250, v2782, (v3251 * v2784)));
                                            float v4890 = (f16tof32((v2670 >> 16u))) * v4885;
                                            float v4891 = f16tof32(v2670);
                                            float v4892 = v4886 * v4891;
                                            float v4893 = v4891 * v4887;
                                            float v4895 = f16tof32((v3210 >> 16u));
                                            float v4896 = 1.0f / v4890;
                                            float v4897 = v4892 * v4896;
                                            bool v4898 = v4892 == 0.0f;
                                            float v4900 = v4893 * v4896;
                                            bool v4901 = v4893 == 0.0f;
                                            float v4904 = mad(mad(v4895, -0.5f, -0.0f), (v4898 ? 0.0f : v4897), 0.5f);
                                            float v4905 = mad(v4881, (v4901 ? 0.0f : v4900), 0.5f);
                                            float4 v4906 = v3271.SampleLevel(smp2, float2(v4905, v4904), 0.0f);
                                            v4911 = v4906.x;
                                            v4912 = v4906.y;
                                            v4913 = v4906.z;
                                        }
                                        else
                                        {
                                            v4911 = 1.0f;
                                            v4912 = 1.0f;
                                            v4913 = 1.0f;
                                        }
                                        float v4915 = rsqrt((max(v4705, asfloat(0x00800000u))));
                                        float v4916 = v4698 * v4915;
                                        float v4917 = v4699 * v4915;
                                        float v4918 = v4700 * v4915;
                                        float v4919 = v4781 * v4725;
                                        float v4920 = v4781 * v4724;
                                        if (v3255)
                                        {
                                            float v4923 = v3251 * v4698;
                                            float v4924 = v2700 * v4698;
                                            float v4925 = v3251 * v4848;
                                            float v4926 = 1.0f + v4737;
                                            float v4927 = -v4699;
                                            float v4929 = mad(v4927, v3250, (-v4923));
                                            float v4931 = mad(v4927, v2702, (-v4924));
                                            float v4933 = mad(v3250, v4850, v4925);
                                            float v4934 = -v4700;
                                            float v4935 = mad(v4934, v3252, v4929);
                                            float v4937 = mad(v2702, v4850, (v2700 * v4848));
                                            float v4938 = 1.0f / v4926;
                                            float v4941 = saturate((f16tof32(v3244) * v4737));
                                            float v4944 = mad(v4934, v2701, v4931) * v3258;
                                            float v4948 = mad((v4935 * f16tof32(v3211)), v4938, v3259);
                                            float v4951 = mad(v3256, mad(v3252, v4849, v4933), v3259);
                                            float v4953 = mad((-mad(v2701, v4849, v4937)), v3258, v3261);
                                            float4 v4954 = v3272.SampleLevel(smp3, float2(v4948, (mad(v4938, (-v4944), v3261))), (v3257 * v4941));
                                            float v4955 = v4954.x;
                                            float v4956 = v4954.y;
                                            float v4957 = v4954.z;
                                            float4 v4958 = v3272.SampleLevel(smp3, float2(v4951, v4953), v3263);
                                            float v4959 = v4958.x;
                                            float v4960 = v4958.y;
                                            float v4961 = v4958.z;
                                            v4963 = v2779;
                                            v4964 = v4918;
                                            v4965 = v4917;
                                            v4966 = v4916;
                                            v4967 = v4781;
                                            v4968 = v4920;
                                            v4969 = v4919;
                                            v4970 = v4826;
                                            v4971 = v4827;
                                            v4972 = v4875;
                                            v4973 = v4828;
                                            v4974 = v4867;
                                            v4975 = v4870;
                                            v4976 = v4874;
                                            v4977 = v4864;
                                            v4978 = v4911;
                                            v4979 = v4912;
                                            v4980 = v4913;
                                            v4981 = v4959;
                                            v4982 = v4960;
                                            v4983 = v4961;
                                            v4984 = v4955;
                                            v4985 = v4956;
                                            v4986 = v4957;
                                        }
                                        else
                                        {
                                            v4963 = v2779;
                                            v4964 = v4918;
                                            v4965 = v4917;
                                            v4966 = v4916;
                                            v4967 = v4781;
                                            v4968 = v4920;
                                            v4969 = v4919;
                                            v4970 = v4826;
                                            v4971 = v4827;
                                            v4972 = v4875;
                                            v4973 = v4828;
                                            v4974 = v4867;
                                            v4975 = v4870;
                                            v4976 = v4874;
                                            v4977 = v4864;
                                            v4978 = v4911;
                                            v4979 = v4912;
                                            v4980 = v4913;
                                            v4981 = 1.0f;
                                            v4982 = 1.0f;
                                            v4983 = 1.0f;
                                            v4984 = 1.0f;
                                            v4985 = 1.0f;
                                            v4986 = 1.0f;
                                        }
                                    }
                                    else
                                    {
                                        TextureCube<float4> v3275 = ResourceDescriptorHeap[v3267];
                                        TextureCube<float4> v3276 = ResourceDescriptorHeap[v3268];
                                        if (0u != v3188)
                                        {
                                            float v3613 = f16tof32((v2671 >> 16u));
                                            if (2u != v3188)
                                            {
                                                if (-0.0f > v3243)
                                                {
                                                    // Finish each area-light edge before starting the next cross product.
                                                    float4 v4219 = lightPosition;
                                                    float v4419 = v854 - v4219.y;
                                                    float v4427 = v862 - v4219.x;
                                                    float v4420 = v698 - v4219.z;
                                                    float v4318 = (saturate(mad(v3264, v2779, v3197))) * v3182;
                                                    float v4101 = -v2677;
                                                    float v4091 = -v2676;
                                                    float v4102 = mad(v4101, v2701, (mad(v4091, v2702, (-(v2700 * v2675)))));
                                                    bool v4109 = 0.0f <= v4102;
                                                    uint v4083 = asuint(v3187);
                                                    uint v4116 = v4083 ^ 2147483648u;
                                                    float v4125 = -(asfloat((v4109 ? v4083 : v4116)));
                                                    float v4103 = mad(v4101, v3252, (mad(v4091, v3250, (-(v3251 * v2675)))));
                                                    float v4111 = -v4103;
                                                    float v4128 = mad(v4125, v2701, mad(v4111, v3252, v4101));
                                                    float v4127 = mad(v4125, v2702, mad(v4111, v3250, v4091));
                                                    float v4112 = -v2675;
                                                    float v4126 = mad(v4125, v2700, mad(v4111, v3251, v4112));
                                                    float v4145 = mad(v4128, v4128, (mad(v4127, v4127, (v4126 * v4126))));
                                                    float v4151 = rsqrt((max(v4145, asfloat(0x00800000u))));
                                                    float v4177 = mad(v2702, (v4151 * v4127), (v2700 * (v4151 * v4126)));
                                                    uint v4183 = asuint(mad(v2701, (v4151 * v4128), v4177));
                                                    uint v4266 = v4183 ^ 2147483648u;
                                                    uint v4229 = lightHeader.w;
                                                    float v4290 = mad((asfloat((v4109 ? v4266 : v4183))), f16tof32(v4229), (f16tof32((v4229 >> 16u))));
                                                    float v4291 = saturate(v4290);
                                                    float v4331 = v4318 * mad(-2.0f, v4291, 3.0f);
                                                    bool v4110 = 0.0f <= v4103;
                                                    uint v4084 = asuint(v3613);
                                                    uint v4120 = v4084 ^ 2147483648u;
                                                    float v4131 = -(asfloat((v4110 ? v4084 : v4120)));
                                                    float v4118 = -v4102;
                                                    float v4134 = mad(v4131, v3252, mad(v4118, v2701, v4101));
                                                    float v4137 = mad(v4131, v3250, mad(v4118, v2702, v4091));
                                                    float v4132 = mad(v4131, v3251, mad(v4118, v2700, v4112));
                                                    float v4149 = mad(v4134, v4134, (mad(v4137, v4137, (v4132 * v4132))));
                                                    float v4159 = rsqrt((max(v4149, asfloat(0x00800000u))));
                                                    float v4187 = mad(v3250, (v4159 * v4137), (v3251 * (v4159 * v4132)));
                                                    uint v4201 = asuint(mad(v3252, (v4159 * v4134), v4187));
                                                    uint v4277 = v4201 ^ 2147483648u;
                                                    float v4297 = f16tof32(v2670);
                                                    float v4299 = f16tof32((v2670 >> 16u));
                                                    float v4300 = mad((asfloat((v4110 ? v4277 : v4201))), v4297, v4299);
                                                    float v4301 = saturate(v4300);
                                                    float v4269 = (f16tof32(asuint(v4219.w))) * v2779;
                                                    float v4302 = (saturate((mad((-v4269), v4269, 1.0f)))) * v4291;
                                                    float v4310 = v4302 * v4301;
                                                    float v4403 = (v4331 * mad(v4301, -2.0f, 3.0f)) * (v4310 * v4310);
                                                    float v4412 = v3204 * v4403;
                                                    float v4108 = mad(v2701, v3187, (-(v3252 * v3613)));
                                                    float v4148 = v4108 + v2677;
                                                    float v4098 = mad(v2702, v3187, (-(v3250 * v3613)));
                                                    float v4123 = v4098 + v2676;
                                                    float v4105 = mad(v2700, v3187, (-(v3251 * v3613)));
                                                    float v4140 = v4105 + v2675;
                                                    float v4163 = mad(v4148, v4148, (mad(v4123, v4123, (v4140 * v4140))));
                                                    float v4175 = rsqrt((max(v4163, asfloat(0x00800000u))));
                                                    float v4194 = v4175 * v4140;
                                                    float v4166 = mad((-v3252), v3613, (mad(v3187, (-v2701), v2677)));
                                                    float v4157 = mad((-v3250), v3613, (mad(v3187, (-v2702), v2676)));
                                                    float v4143 = mad((-v3251), v3613, (mad(v3187, (-v2700), v2675)));
                                                    float v4178 = mad(v4166, v4166, (mad(v4157, v4157, (v4143 * v4143))));
                                                    float v4185 = rsqrt((max(v4178, asfloat(0x00800000u))));
                                                    float v4196 = v4185 * v4157;
                                                    float v4195 = v4175 * v4123;
                                                    float v4199 = v4185 * v4143;
                                                    float v4243 = mad(v4194, v4196, (-(v4195 * v4199)));
                                                    float v4188 = v4175 * v4148;
                                                    float v4198 = v4185 * v4166;
                                                    float v4233 = mad(v4188, v4199, (-(v4194 * v4198)));
                                                    float v4212 = mad(v4195, v4198, (-(v4188 * v4196)));
                                                    float v4250 = mad(v4243, v4243, (mad(v4233, v4233, (v4212 * v4212))));
                                                    float v4257 = rsqrt((max(v4250, asfloat(0x00800000u))));
                                                    float v4307 = v4257 * v4243;
                                                    float v4168 = mad(v3613, v3252, mad(v2701, v3187, v2677));
                                                    float v4161 = mad(v3613, v3250, mad(v2702, v3187, v2676));
                                                    float v4147 = mad(v3613, v3251, mad(v2700, v3187, v2675));
                                                    float v4181 = mad(v4168, v4168, (mad(v4161, v4161, (v4147 * v4147))));
                                                    float v4191 = rsqrt((max(v4181, asfloat(0x00800000u))));
                                                    float v4205 = v4191 * v4147;
                                                    float v4206 = v4191 * v4161;
                                                    float v4247 = mad(v4205, v4195, (-(v4206 * v4194)));
                                                    float v4202 = v4191 * v4168;
                                                    float v4236 = mad(v4202, v4194, (-(v4205 * v4188)));
                                                    float v4231 = mad(v4206, v4188, (-(v4202 * v4195)));
                                                    float v4254 = mad(v4247, v4247, (mad(v4236, v4236, (v4231 * v4231))));
                                                    float v4265 = rsqrt((max(v4254, asfloat(0x00800000u))));
                                                    float v4308 = v4265 * v4247;
                                                    float v4303 = v4257 * v4233;
                                                    float v4304 = v4265 * v4236;
                                                    float v4292 = v4257 * v4212;
                                                    float v4293 = v4265 * v4231;
                                                    float v4316 = mad(v4307, v4308, (mad(v4303, v4304, (v4292 * v4293))));
                                                    bool v4323 = -0.0f > v4316;
                                                    float v4321 = abs(v4316);
                                                    float v4322 = mad(asfloat(0xbb8edf71u), v4321, asfloat(0x3c9f7a3du));
                                                    float v4327 = mad(v4322, v4321, asfloat(0xbd38da84u));
                                                    float v4332 = mad(v4327, v4321, asfloat(0x3db42b3cu));
                                                    float v4337 = mad(v4332, v4321, asfloat(0xbe5bae85u));
                                                    float v4343 = mad(v4337, v4321, asfloat(0x3fc90fdbu));
                                                    float v4342 = sqrt((1.0f - v4321));
                                                    float v4353 = v4343 * v4342;
                                                    float v4355 = mad((-v4343), v4342, asfloat(0x40490fdbu));
                                                    float v4381 = asfloat(0xc0c90fdbu) + (v4323 ? v4353 : v4355);
                                                    float v4193 = v2677 - v4108;
                                                    float v4189 = v2676 - v4098;
                                                    float v4176 = v2675 - v4105;
                                                    float v4203 = mad(v4193, v4193, (mad(v4189, v4189, (v4176 * v4176))));
                                                    float v4209 = rsqrt((max(v4203, asfloat(0x00800000u))));
                                                    float v4240 = v4209 * v4176;
                                                    float v4241 = v4209 * v4189;
                                                    float v4272 = mad(v4240, v4206, (-(v4241 * v4205)));
                                                    float v4239 = v4209 * v4193;
                                                    float v4260 = mad(v4239, v4205, (-(v4240 * v4202)));
                                                    float v4253 = mad(v4241, v4202, (-(v4239 * v4206)));
                                                    float v4281 = mad(v4272, v4272, (mad(v4260, v4260, (v4253 * v4253))));
                                                    float v4295 = rsqrt((max(v4281, asfloat(0x00800000u))));
                                                    float v4320 = v4295 * v4272;
                                                    float v4317 = v4295 * v4260;
                                                    float v4315 = v4295 * v4253;
                                                    float v4330 = mad(v4308, v4320, (mad(v4304, v4317, (v4293 * v4315))));
                                                    bool v4365 = -0.0f > v4330;
                                                    float v4338 = abs(v4330);
                                                    float v4339 = mad(asfloat(0xbb8edf71u), v4338, asfloat(0x3c9f7a3du));
                                                    float v4344 = mad(v4339, v4338, asfloat(0xbd38da84u));
                                                    float v4350 = mad(v4344, v4338, asfloat(0x3db42b3cu));
                                                    float v4356 = mad(v4350, v4338, asfloat(0xbe5bae85u));
                                                    float v4361 = mad(v4356, v4338, asfloat(0x3fc90fdbu));
                                                    float v4360 = sqrt((1.0f - v4338));
                                                    float v4369 = v4361 * v4360;
                                                    float v4371 = mad((-v4361), v4360, asfloat(0x40490fdbu));
                                                    float v4393 = v4381 + (v4365 ? v4369 : v4371);
                                                    float v4280 = mad(v4241, v4199, (-(v4240 * v4196)));
                                                    float v4275 = mad(v4240, v4198, (-(v4239 * v4199)));
                                                    float v4263 = mad(v4239, v4196, (-(v4241 * v4198)));
                                                    float v4306 = mad(v4280, v4280, (mad(v4275, v4275, (v4263 * v4263))));
                                                    float v4314 = rsqrt((max(v4306, asfloat(0x00800000u))));
                                                    float v4328 = v4314 * v4280;
                                                    float v4326 = v4314 * v4275;
                                                    float v4324 = v4314 * v4263;
                                                    float v4340 = mad(v4320, v4328, (mad(v4317, v4326, (v4315 * v4324))));
                                                    bool v4378 = -0.0f > v4340;
                                                    float v4345 = abs(v4340);
                                                    float v4346 = mad(asfloat(0xbb8edf71u), v4345, asfloat(0x3c9f7a3du));
                                                    float v4351 = mad(v4346, v4345, asfloat(0xbd38da84u));
                                                    float v4359 = mad(v4351, v4345, asfloat(0x3db42b3cu));
                                                    float v4363 = mad(v4359, v4345, asfloat(0xbe5bae85u));
                                                    float v4368 = mad(v4363, v4345, asfloat(0x3fc90fdbu));
                                                    float v4364 = sqrt((1.0f - v4345));
                                                    float v4375 = v4368 * v4364;
                                                    float v4377 = mad((-v4368), v4364, asfloat(0x40490fdbu));
                                                    float v4400 = v4393 + (v4378 ? v4375 : v4377);
                                                    float v4347 = mad(v4328, v4307, (mad(v4326, v4303, (v4324 * v4292))));
                                                    bool v4389 = -0.0f > v4347;
                                                    float v4357 = abs(v4347);
                                                    float v4358 = mad(asfloat(0xbb8edf71u), v4357, asfloat(0x3c9f7a3du));
                                                    float v4362 = mad(v4358, v4357, asfloat(0xbd38da84u));
                                                    float v4367 = mad(v4362, v4357, asfloat(0x3db42b3cu));
                                                    float v4373 = mad(v4367, v4357, asfloat(0xbe5bae85u));
                                                    float v4382 = mad(v4373, v4357, asfloat(0x3fc90fdbu));
                                                    float v4372 = sqrt((1.0f - v4357));
                                                    float v4386 = v4382 * v4372;
                                                    float v4388 = mad((-v4382), v4372, asfloat(0x40490fdbu));
                                                    float v4413 = max(0.0f, (v4400 + (v4389 ? v4386 : v4388)));
                                                    float v4426 = v4412 * v4413;
                                                    float v4430 = asfloat(0x3d22f983u) * v4426;
                                                    float v4422 = saturate(v3266);
                                                    float v4396 = mad(v610, v4188, (mad(v608, v4195, (v609 * v4194))));
                                                    float v4391 = mad(v610, v4198, (mad(v608, v4196, (v609 * v4199))));
                                                    float v4395 = mad(v610, v4202, (mad(v608, v4206, (v609 * v4205))));
                                                    float v4414 = (saturate(v4396) + saturate(v4391)) + saturate(v4395);
                                                    float v4402 = mad(v610, v4239, (mad(v608, v4241, (v609 * v4240))));
                                                    float v4428 = mad(4.0f, v4422, (v4414 + saturate(v4402)));
                                                    float v4432 = v4430 * v4428;
                                                    float v4416 = (saturate((-v4396))) + (saturate((-v4391)));
                                                    float v4429 = (v4416 + (saturate((-v4395)))) + (saturate((-v4402)));
                                                    float v4433 = (asfloat(0x3da2f983u) * v4426) * v4429;
                                                    if (v1343)
                                                    {
                                                        float v4438 = mad(v2695, v886, (mad(v2693, v885, (v884 * v2694))));
                                                        float v4439 = mad(asfloat(0x3f8ccccdu), v4438, asfloat(0x3e4ccccdu));
                                                        float v4442 = -(asfloat(0x3a83126fu) + saturate(v4439));
                                                        float v4443 = mad(v2694, v4442, v884);
                                                        float v4444 = mad(v2693, v4442, v885);
                                                        float v4445 = mad(v2695, v4442, v886);
                                                        float v4448 = mad(v2695, v4445, (mad(v2693, v4444, (v4443 * v2694))));
                                                        float v4450 = v3243 * (1.0f / v4448);
                                                        bool v4451 = v3243 == 0.0f;
                                                        float v4452 = v4451 ? 0.0f : v4450;
                                                        float v4453 = mad(v4443, v4452, v4419);
                                                        float v4454 = mad(v4444, v4452, v4427);
                                                        float v4455 = mad(v4445, v4452, v4420);
                                                        float v4460 = mad(v2701, v4455, (mad(v2702, v4454, (v2700 * v4453))));
                                                        float v4461 = mad(v3252, v4455, (mad(v3250, v4454, (v3251 * v4453))));
                                                        float v4462 = -v3187;
                                                        float v4466 = max(min(v4460, v4462), (min(max(v4460, v4462), v3187)));
                                                        float v4467 = -v3613;
                                                        float v4471 = max(min(v4461, v4467), (min(max(v4461, v4467), v3613)));
                                                        float v4475 = mad(v3251, v4471, mad(v4466, v2700, v2675));
                                                        float v4476 = mad(v3250, v4471, mad(v4466, v2702, v2676));
                                                        float v4477 = mad(v3252, v4471, mad(v4466, v2701, v2677));
                                                        float v4480 = mad(v4477, v4477, (mad(v4476, v4476, (v4475 * v4475))));
                                                        float v4482 = rsqrt((max(v4480, asfloat(0x00800000u))));
                                                        v4487 = (v4477 * v4482);
                                                        v4488 = (v4476 * v4482);
                                                        v4489 = (v4475 * v4482);
                                                    }
                                                    else
                                                    {
                                                        v4487 = v2783;
                                                        v4488 = v2782;
                                                        v4489 = v2784;
                                                    }
                                                    float v4492 = mad(v1877, v2695, (mad(v2693, v1875, (v1876 * v2694))));
                                                    float v4495 = -(asfloat(0x3a83126fu) + saturate(v4492));
                                                    float v4496 = mad(v2694, v4495, v1876);
                                                    float v4497 = mad(v2693, v4495, v1875);
                                                    float v4498 = mad(v2695, v4495, v1877);
                                                    float v4501 = mad(v2695, v4498, (mad(v2693, v4497, (v4496 * v2694))));
                                                    float v4503 = v3243 * (1.0f / v4501);
                                                    bool v4504 = v3243 == 0.0f;
                                                    float v4505 = v4504 ? 0.0f : v4503;
                                                    float v4506 = mad(v4496, v4505, v4419);
                                                    float v4507 = mad(v4497, v4505, v4427);
                                                    float v4508 = mad(v4498, v4505, v4420);
                                                    float v4513 = mad(v2701, v4508, (mad(v2702, v4507, (v2700 * v4506))));
                                                    float v4514 = mad(v3252, v4508, (mad(v3250, v4507, (v3251 * v4506))));
                                                    float v4515 = -v3187;
                                                    float v4519 = max(min(v4513, v4515), (min(max(v4513, v4515), v3187)));
                                                    float v4520 = -v3613;
                                                    float v4524 = max(min(v4514, v4520), (min(max(v4514, v4520), v3613)));
                                                    float v4528 = mad(v3251, v4524, mad(v2700, v4519, v2675));
                                                    float v4529 = mad(v3250, v4524, mad(v2702, v4519, v2676));
                                                    float v4530 = mad(v3252, v4524, mad(v2701, v4519, v2677));
                                                    float v4533 = mad(v4530, v4530, (mad(v4529, v4529, (v4528 * v4528))));
                                                    float v4535 = rsqrt((asfloat(0x358637bdu) + v4533));
                                                    float v4536 = v4528 * v4535;
                                                    bool v4537 = v4528 == 0.0f;
                                                    float v4538 = v4537 ? 0.0f : v4536;
                                                    float v4539 = v4529 * v4535;
                                                    bool v4540 = v4529 == 0.0f;
                                                    float v4541 = v4540 ? 0.0f : v4539;
                                                    float v4542 = v4530 * v4535;
                                                    bool v4543 = v4530 == 0.0f;
                                                    float v4544 = v4543 ? 0.0f : v4542;
                                                    float v4551 = mad(v2695, (-v4544), (-(mad(v2693, v4541, (v2694 * v4538)))));
                                                    float v4553 = ((v4535 * v4535) * v4403) * saturate(v4551);
                                                    if (v3254)
                                                    {
                                                        float v4563 = (1.0f / (1.0f - v3243)) * 0.5f;
                                                        float v4569 = mad(((v4103 * (f16tof32((v3244 >> 16u)))) * f16tof32(v3210)), v4563, 0.5f);
                                                        float v4571 = mad((-((v4102 * f16tof32(v3244)) * (f16tof32((v3210 >> 16u))))), v4563, 0.5f);
                                                        float4 v4572 = v3271.SampleLevel(v841, float2(v4569, v4571), 0.0f);
                                                        v4577 = v4572.x;
                                                        v4578 = v4572.y;
                                                        v4579 = v4572.z;
                                                    }
                                                    else
                                                    {
                                                        v4577 = 1.0f;
                                                        v4578 = 1.0f;
                                                        v4579 = 1.0f;
                                                    }
                                                    if (v3255)
                                                    {
                                                        uint v4582 = v3244 >> 16u;
                                                        float v4587 = 1.0f / (1.0f - v3243);
                                                        float v4589 = mad(v3258, (-v4513), v3261);
                                                        float v4590 = mad((v4103 * f16tof32(v3211)), v4587, v3259);
                                                        float v4592 = mad(v4587, (-(v4102 * v3258)), v3261);
                                                        float v4597 = mad(v3256, v4514, v3259);
                                                        float v4598 = (-0.5f * v3243) * (f16tof32(v4582) + f16tof32(v3244));
                                                        float4 v4601 = v3272.SampleLevel(smp3, float2(v4590, v4592), (v3257 * saturate(v4598)));
                                                        float v4602 = v4601.x;
                                                        float v4603 = v4601.y;
                                                        float v4604 = v4601.z;
                                                        float4 v4605 = v3272.SampleLevel(smp3, float2(v4597, v4589), v3263);
                                                        float v4606 = v4605.x;
                                                        float v4607 = v4605.y;
                                                        float v4608 = v4605.z;
                                                        v4610 = v4426;
                                                        v4611 = v4432;
                                                        v4612 = v4433;
                                                        v4613 = v4487;
                                                        v4614 = v4488;
                                                        v4615 = v4553;
                                                        v4616 = v4489;
                                                        v4617 = v4541;
                                                        v4618 = v4544;
                                                        v4619 = v4538;
                                                        v4620 = v4535;
                                                        v4621 = v4577;
                                                        v4622 = v4578;
                                                        v4623 = v4579;
                                                        v4624 = v4606;
                                                        v4625 = v4607;
                                                        v4626 = v4608;
                                                        v4627 = v4602;
                                                        v4628 = v4603;
                                                        v4629 = v4604;
                                                    }
                                                    else
                                                    {
                                                        v4610 = v4426;
                                                        v4611 = v4432;
                                                        v4612 = v4433;
                                                        v4613 = v4487;
                                                        v4614 = v4488;
                                                        v4615 = v4553;
                                                        v4616 = v4489;
                                                        v4617 = v4541;
                                                        v4618 = v4544;
                                                        v4619 = v4538;
                                                        v4620 = v4535;
                                                        v4621 = v4577;
                                                        v4622 = v4578;
                                                        v4623 = v4579;
                                                        v4624 = 1.0f;
                                                        v4625 = 1.0f;
                                                        v4626 = 1.0f;
                                                        v4627 = 1.0f;
                                                        v4628 = 1.0f;
                                                        v4629 = 1.0f;
                                                    }
                                                }
                                                else
                                                {
                                                    v4610 = 0.0f;
                                                    v4611 = 0.0f;
                                                    v4612 = 0.0f;
                                                    v4613 = v2783;
                                                    v4614 = v2782;
                                                    v4615 = 0.0f;
                                                    v4616 = v2784;
                                                    v4617 = v2782;
                                                    v4618 = v2783;
                                                    v4619 = v2784;
                                                    v4620 = 1.0f;
                                                    v4621 = 1.0f;
                                                    v4622 = 1.0f;
                                                    v4623 = 1.0f;
                                                    v4624 = 1.0f;
                                                    v4625 = 1.0f;
                                                    v4626 = 1.0f;
                                                    v4627 = 1.0f;
                                                    v4628 = 1.0f;
                                                    v4629 = 1.0f;
                                                }
                                                v4631 = v4610;
                                                v4632 = v4611;
                                                v4633 = v4612;
                                                v4634 = v4613;
                                                v4635 = v4614;
                                                v4636 = v4615;
                                                v4637 = v4616;
                                                v4638 = v4617;
                                                v4639 = v4618;
                                                v4640 = v4619;
                                                v4641 = v4620;
                                                v4642 = v4621;
                                                v4643 = v4622;
                                                v4644 = v4623;
                                                v4645 = v4624;
                                                v4646 = v4625;
                                                v4647 = v4626;
                                                v4648 = v4627;
                                                v4649 = v4628;
                                                v4650 = v4629;
                                                v4963 = v2779;
                                                v4964 = v2783;
                                                v4965 = v2782;
                                                v4966 = v2784;
                                                v4967 = v4631;
                                                v4968 = v4632;
                                                v4969 = v4633;
                                                v4970 = v4634;
                                                v4971 = v4635;
                                                v4972 = v4636;
                                                v4973 = v4637;
                                                v4974 = v4638;
                                                v4975 = v4639;
                                                v4976 = v4640;
                                                v4977 = v4641;
                                                v4978 = v4642;
                                                v4979 = v4643;
                                                v4980 = v4644;
                                                v4981 = v4645;
                                                v4982 = v4646;
                                                v4983 = v4647;
                                                v4984 = v4648;
                                                v4985 = v4649;
                                                v4986 = v4650;
                                            }
                                            else
                                            {
                                                float v3616 = v3242 * v3242;
                                                float4 v3619 = lightPosition;
                                                uint v3624 = asuint(v3619.w);
                                                float v3625 = v3613 * v2694;
                                                float v3626 = v3613 * v2693;
                                                float v3627 = v3613 * v2695;
                                                float v3629 = v3613 * v3613;
                                                float v3631 = mad(v3627, v3627, (mad(v3626, v3626, (v3625 * v3625))));
                                                float v3632 = mad(v3613, -0.5f, -0.0f);
                                                float v3633 = mad(v2694, v3632, v3619.y);
                                                float v3634 = mad(v2693, v3632, v3619.x);
                                                float v3635 = mad(v2695, v3632, v3619.z);
                                                float v3639 = v3635 - v698;
                                                float v3642 = mad((v862 - v3634), v3626, ((v854 - v3633) * v3625));
                                                float v3643 = mad((v698 - v3635), v3627, v3642);
                                                float v3644 = v3643 * (1.0f / v3631);
                                                bool v3645 = v3643 == 0.0f;
                                                float v3647 = saturate((v3645 ? 0.0f : v3644));
                                                float v3648 = mad(v3647, v3625, v3633);
                                                float v3649 = mad(v3647, v3626, v3634);
                                                float v3650 = mad(v3647, v3627, v3635);
                                                float v3651 = v3648 - v854;
                                                float v3652 = v3649 - v862;
                                                float v3653 = v3650 - v698;
                                                float v3656 = mad(v3653, v3653, (mad(v3652, v3652, (v3651 * v3651))));
                                                float v3658 = rsqrt((max(v3656, asfloat(0x00800000u))));
                                                float v3660 = v3651 * v3658;
                                                float v3661 = v3652 * v3658;
                                                float v3662 = v3653 * v3658;
                                                float v3664 = v3616 * (1.0f / v3656);
                                                bool v3665 = v3616 == 0.0f;
                                                float v3666 = v3665 ? 0.0f : v3664;
                                                float v3669 = mad(v610, v3662, (mad(v608, v3661, (v609 * v3660))));
                                                uint v3672 = asuint((sqrt(abs(v3669))));
                                                float v3673 = mad(asfloat(0x3c257eb5u), rsqrt(v3666), asfloat(0xbc257eb5u));
                                                bool v3675 = 0.0f > v3669;
                                                uint v3677 = v3672 ^ 2147483648u;
                                                float v3680 = mad((asfloat((v3675 ? v3677 : v3672))), 0.5f, 0.5f);
                                                float4 v3681 = t2_12.SampleLevel(v841, float2(v3680, (sqrt(saturate(v3673)))), 0.0f);
                                                float v3682 = v3681.x;
                                                float v3683 = v3681.y;
                                                float v3685 = v3656 * f16tof32(v3624);
                                                float v3688 = saturate((mad((-v3685), v3685, 1.0f)));
                                                float v3690 = v3633 - v854;
                                                float v3695 = v3634 - v862;
                                                float v3696 = ((v3688 * v3688) * v3182) * (saturate(mad(v3656, v3264, v3197)));
                                                float v3699 = (v3204 * v3666) * v3696;
                                                float v3700 = mad(v3639, v3627, (mad(v3695, v3626, (v3690 * v3625))));
                                                if (v1343)
                                                {
                                                    float v3703 = -v885;
                                                    float v3704 = -v884;
                                                    float v3709 = -v886;
                                                    float v3710 = mad(v3627, v3709, (mad(v3626, v3703, (v3625 * v3704))));
                                                    float v3711 = mad(v3639, v3709, (mad(v3695, v3703, (v3690 * v3704))));
                                                    float v3715 = mad(v3710, v3711, (-v3700));
                                                    float v3717 = v3715 * (1.0f / (mad(v3710, (-v3710), v3629)));
                                                    bool v3718 = v3715 == 0.0f;
                                                    float v3720 = saturate((v3718 ? 0.0f : v3717));
                                                    float v3721 = mad(v3720, v3625, v3690);
                                                    float v3722 = mad(v3720, v3626, v3695);
                                                    float v3723 = mad(v3720, v3627, v3639);
                                                    float v3726 = mad(v3709, v3723, (mad(v3703, v3722, (v3704 * v3721))));
                                                    float v3728 = mad(v3726, v3704, (-v3721));
                                                    float v3730 = mad(v3726, v3703, (-v3722));
                                                    float v3732 = mad(v3726, v3709, (-v3723));
                                                    float v3735 = mad(v3732, v3732, (mad(v3730, v3730, (v3728 * v3728))));
                                                    float v3738 = saturate((v3242 * rsqrt(v3735)));
                                                    float v3739 = mad(v3738, v3728, v3721);
                                                    float v3740 = mad(v3738, v3730, v3722);
                                                    float v3741 = mad(v3738, v3732, v3723);
                                                    float v3744 = mad(v3741, v3741, (mad(v3740, v3740, (v3739 * v3739))));
                                                    float v3746 = rsqrt((max(v3744, asfloat(0x00800000u))));
                                                    v3751 = (v3740 * v3746);
                                                    v3752 = (v3739 * v3746);
                                                    v3753 = (v3741 * v3746);
                                                }
                                                else
                                                {
                                                    v3751 = v2782;
                                                    v3752 = v2784;
                                                    v3753 = v2783;
                                                }
                                                float v3754 = v3648 - v854;
                                                float3 v3758 = lightPosition.xyz;
                                                float v3764 = asfloat(0x3b808081u) * (float((v3238 >> 24u)));
                                                float v3767 = mad(v3764, (v3758.x - v3649), (v3649 - v862));
                                                float v3769 = mad(v3764, (v3758.z - v3650), (v3650 - v698));
                                                float v3770 = mad(v3764, (v3758.y - v3648), v3754);
                                                float v3771 = v3662 - v1877;
                                                float v3775 = v3661 - v1875;
                                                float v3779 = v2647 * v2647;
                                                float v3780 = mad(v3252, v3769, (mad(v3250, v3767, (v3251 * v3770))));
                                                float v3783 = mad((-v2701), v3769, (-(mad(v2702, v3767, (v2700 * v3770)))));
                                                float v3784 = mad(v2695, v3769, (mad(v2693, v3767, (v2694 * v3770))));
                                                float v3786 = mad(v3775, v3779, v1875);
                                                float v3787 = mad((v3660 - v1876), v3779, v1876);
                                                float v3788 = mad(v3771, v3779, v1877);
                                                float v3793 = mad(v3788, v3627, (mad(v3786, v3626, (v3787 * v3625))));
                                                float v3794 = mad(v3788, v3639, (mad(v3786, v3695, (v3787 * v3690))));
                                                float v3798 = mad(v3793, v3794, (-v3700));
                                                float v3800 = v3798 * (1.0f / (mad((-v3793), v3793, v3629)));
                                                bool v3801 = v3798 == 0.0f;
                                                float v3803 = saturate((v3801 ? 0.0f : v3800));
                                                float v3804 = mad(v3803, v3625, v3690);
                                                float v3805 = mad(v3803, v3626, v3695);
                                                float v3806 = mad(v3803, v3627, v3639);
                                                float v3809 = mad(v3806, v3788, (mad(v3805, v3786, (v3804 * v3787))));
                                                float v3811 = mad(v3809, v3787, (-v3804));
                                                float v3813 = mad(v3809, v3786, (-v3805));
                                                float v3815 = mad(v3809, v3788, (-v3806));
                                                float v3818 = mad(v3815, v3815, (mad(v3813, v3813, (v3811 * v3811))));
                                                float v3821 = v3242 * (rsqrt((asfloat(0x38d1b717u) + v3818)));
                                                float v3822 = saturate(v3821);
                                                float v3823 = mad(v3822, v3811, v3804);
                                                float v3824 = mad(v3822, v3813, v3805);
                                                float v3825 = mad(v3822, v3815, v3806);
                                                float v3826 = v3822 * v3813;
                                                float v3827 = v3822 * v3811;
                                                float v3829 = v3822 * v3815;
                                                float v3831 = mad(v3825, v3825, (mad(v3824, v3824, (v3823 * v3823))));
                                                float v3833 = rsqrt((asfloat(0x38d1b717u) + v3831));
                                                float v3834 = v3833 * v3833;
                                                float v3835 = v3824 * v3833;
                                                bool v3836 = v3824 == 0.0f;
                                                float v3837 = v3836 ? 0.0f : v3835;
                                                float v3838 = v3825 * v3833;
                                                bool v3839 = v3825 == 0.0f;
                                                float v3840 = v3839 ? 0.0f : v3838;
                                                float v3841 = v3834 * v3696;
                                                float v3842 = v3823 * v3833;
                                                bool v3843 = v3823 == 0.0f;
                                                float v3844 = v3843 ? 0.0f : v3842;
                                                if (v3254)
                                                {
                                                    float v3847 = abs(v3780);
                                                    float v3848 = abs(v3783);
                                                    float v3849 = abs(v3784);
                                                    bool v3850 = v3849 >= v3847;
                                                    bool v3851 = v3849 >= v3848;
                                                    bool v3852 = v3850 && v3851;
                                                    bool v3853 = v3848 >= v3847;
                                                    float v3854 = v3853 ? v3783 : v3780;
                                                    float v3856 = (v3852 ? v3784 : v3854) * 2.0f;
                                                    bool v3857 = v3784 < 0.0f;
                                                    bool v3858 = v3780 < 0.0f;
                                                    float v3859 = -v3780;
                                                    float v3860 = -v3784;
                                                    float v3861 = v3857 ? v3859 : v3780;
                                                    float v3862 = v3858 ? v3784 : v3860;
                                                    float v3863 = v3853 ? v3780 : v3862;
                                                    float v3864 = v3852 ? v3861 : v3863;
                                                    float v3866 = 1.0f / abs(v3856);
                                                    bool v3867 = v3783 < 0.0f;
                                                    float v3868 = -v3783;
                                                    float v3869 = v3867 ? v3860 : v3784;
                                                    float v3870 = v3853 ? v3869 : v3868;
                                                    float v3871 = v3852 ? v3868 : v3870;
                                                    uint v3872 = v3857 ? 5u : 4u;
                                                    uint v3873 = v3867 ? 3u : 2u;
                                                    uint v3874 = v3858 ? 1u : 0u;
                                                    uint v3875 = v3853 ? v3873 : v3874;
                                                    uint v3876 = v3852 ? v3872 : v3875;
                                                    float v3881 = mad(((v3864 * v3866) + 1.5f), 2.0f, -3.0f);
                                                    float v3882 = mad(((v3871 * v3866) + 1.5f), 2.0f, -3.0f);
                                                    float v3883 = -v3881;
                                                    float v3884 = -v3882;
                                                    bool v3885 = v3876 == 1u;
                                                    float v3886 = v3885 ? -1.0f : 1.0f;
                                                    bool v3887 = v3876 == 2u;
                                                    bool v3888 = v3876 == 3u;
                                                    bool v3889 = v3888 || v3887;
                                                    bool v3890 = v3876 == 4u;
                                                    bool v3891 = v3890 || v3889;
                                                    float v3892 = v3891 ? v3881 : v3886;
                                                    bool v3893 = v3876 == 5u;
                                                    float v3894 = v3893 ? v3883 : v3892;
                                                    float v3895 = v3887 ? 1.0f : v3884;
                                                    float v3896 = v3888 ? -1.0f : v3895;
                                                    float v3897 = v3885 ? v3881 : v3883;
                                                    float v3898 = v3887 ? v3882 : v3897;
                                                    float v3899 = v3888 ? v3884 : v3898;
                                                    float v3900 = v3890 ? 1.0f : v3899;
                                                    float4 v3902 = v3275.SampleLevel(v841, float3(v3894, v3896, (v3893 ? -1.0f : v3900)), 0.0f);
                                                    v3907 = v3902.x;
                                                    v3908 = v3902.y;
                                                    v3909 = v3902.z;
                                                }
                                                else
                                                {
                                                    v3907 = 1.0f;
                                                    v3908 = 1.0f;
                                                    v3909 = 1.0f;
                                                }
                                                float v3910 = v3699 * v3683;
                                                float v3911 = v3699 * v3682;
                                                if (v3255)
                                                {
                                                    float v3914 = v3242 * v3242;
                                                    float v3916 = mad((-v3827), v2650, v3823);
                                                    float v3917 = v3804 * v3804;
                                                    float v3919 = mad((-v3826), v2650, v3824);
                                                    float v3921 = mad((-v3829), v2650, v3825);
                                                    float3 v3923 = lightPosition.xyz;
                                                    float v3924 = v3923.x;
                                                    float v3925 = v3923.y;
                                                    float v3926 = v3923.z;
                                                    float v3927 = v3916 * v3833;
                                                    bool v3928 = v3916 == 0.0f;
                                                    float v3929 = v3928 ? 0.0f : v3927;
                                                    float v3930 = mad(v3805, v3805, v3917);
                                                    float v3931 = v3919 * v3833;
                                                    bool v3932 = v3919 == 0.0f;
                                                    float v3933 = v3932 ? 0.0f : v3931;
                                                    float v3934 = v3921 * v3833;
                                                    bool v3935 = v3921 == 0.0f;
                                                    float v3936 = v3935 ? 0.0f : v3934;
                                                    float v3939 = mad(v3933, v3805, (v3929 * v3804));
                                                    float v3940 = v3914 - mad(v3806, v3806, v3930);
                                                    float v3941 = abs(v3780);
                                                    float v3942 = abs(v3783);
                                                    float v3943 = abs(v3784);
                                                    bool v3944 = v3943 >= v3941;
                                                    bool v3945 = v3943 >= v3942;
                                                    bool v3946 = v3944 && v3945;
                                                    bool v3947 = v3942 >= v3941;
                                                    bool v3948 = v3783 < 0.0f;
                                                    float v3949 = -v3783;
                                                    float v3950 = -v3784;
                                                    float v3951 = v3948 ? v3950 : v3784;
                                                    float v3952 = v3947 ? v3951 : v3949;
                                                    float v3953 = v3946 ? v3949 : v3952;
                                                    float v3954 = mad(v3936, v3806, v3939);
                                                    bool v3955 = v3784 < 0.0f;
                                                    bool v3956 = v3780 < 0.0f;
                                                    float v3957 = -v3780;
                                                    float v3958 = v3955 ? v3957 : v3780;
                                                    float v3959 = v3956 ? v3784 : v3950;
                                                    float v3960 = v3947 ? v3780 : v3959;
                                                    float v3961 = v3946 ? v3958 : v3960;
                                                    float v3964 = v3954 - (sqrt(mad(v3954, v3954, v3940)));
                                                    float v3966 = mad(v3964, v3933, (v862 - v3924));
                                                    float v3968 = mad(v3964, v3929, (v854 - v3925));
                                                    float v3970 = mad(v3964, v3936, (v698 - v3926));
                                                    float v3974 = mad(v3250, v3966, (v3251 * v3968));
                                                    float v3975 = mad(v2702, v3966, (v2700 * v3968));
                                                    float v3976 = mad(v2693, v3966, (v2694 * v3968));
                                                    float v3977 = v3947 ? v3783 : v3780;
                                                    float v3979 = (v3946 ? v3784 : v3977) * 2.0f;
                                                    uint v3980 = v3955 ? 5u : 4u;
                                                    uint v3981 = v3948 ? 3u : 2u;
                                                    uint v3982 = v3956 ? 1u : 0u;
                                                    uint v3983 = v3947 ? v3981 : v3982;
                                                    uint v3984 = v3946 ? v3980 : v3983;
                                                    float v3985 = mad(v3252, v3970, v3974);
                                                    float v3986 = mad(v2701, v3970, v3975);
                                                    float v3988 = 1.0f / abs(v3979);
                                                    float v3989 = mad(v2695, v3970, v3976);
                                                    float v3990 = 40.0f * v3242;
                                                    float v3995 = mad(((v3961 * v3988) + 1.5f), 2.0f, -3.0f);
                                                    float v3996 = mad(((v3953 * v3988) + 1.5f), 2.0f, -3.0f);
                                                    float v3997 = -v3995;
                                                    float v3998 = -v3996;
                                                    bool v3999 = v3984 == 1u;
                                                    float v4000 = v3999 ? -1.0f : 1.0f;
                                                    bool v4001 = v3984 == 2u;
                                                    bool v4002 = v3984 == 3u;
                                                    bool v4003 = v4002 || v4001;
                                                    bool v4004 = v3984 == 4u;
                                                    bool v4005 = v4004 || v4003;
                                                    float v4006 = v4005 ? v3995 : v4000;
                                                    bool v4007 = v3984 == 5u;
                                                    float v4008 = v4007 ? v3997 : v4006;
                                                    float v4009 = v4001 ? 1.0f : v3998;
                                                    float v4010 = v4002 ? -1.0f : v4009;
                                                    float v4011 = v3999 ? v3995 : v3997;
                                                    float v4012 = v4001 ? v3996 : v4011;
                                                    float v4013 = v4002 ? v3998 : v4012;
                                                    float v4014 = v4004 ? 1.0f : v4013;
                                                    float4 v4016 = v3276.SampleLevel(smp4, float3(v4008, v4010, (v4007 ? -1.0f : v4014)), v3990);
                                                    float v4017 = v4016.x;
                                                    float v4018 = v4016.y;
                                                    float v4019 = v4016.z;
                                                    float v4020 = -v3985;
                                                    float v4021 = -v3989;
                                                    float v4022 = abs(v3985);
                                                    float v4023 = abs(v3986);
                                                    float v4024 = abs(v3989);
                                                    bool v4025 = v4024 >= v4022;
                                                    bool v4026 = v4024 >= v4023;
                                                    bool v4027 = v4025 && v4026;
                                                    bool v4028 = v4023 >= v4022;
                                                    float v4029 = v4028 ? v3986 : v4020;
                                                    float v4031 = (v4027 ? v4021 : v4029) * 2.0f;
                                                    bool v4032 = v4021 < 0.0f;
                                                    bool v4033 = v4020 < 0.0f;
                                                    float v4034 = v4032 ? v3985 : v4020;
                                                    float v4035 = v4033 ? v4021 : v3989;
                                                    float v4036 = v4028 ? v4020 : v4035;
                                                    float v4037 = v4027 ? v4034 : v4036;
                                                    bool v4038 = v3986 < 0.0f;
                                                    float v4039 = -v3986;
                                                    float v4040 = v4038 ? v3989 : v4021;
                                                    float v4041 = v4028 ? v4040 : v4039;
                                                    float v4042 = v4027 ? v4039 : v4041;
                                                    uint v4043 = v4032 ? 5u : 4u;
                                                    uint v4044 = v4038 ? 3u : 2u;
                                                    uint v4045 = v4033 ? 1u : 0u;
                                                    uint v4046 = v4028 ? v4044 : v4045;
                                                    uint v4047 = v4027 ? v4043 : v4046;
                                                    float v4049 = 1.0f / abs(v4031);
                                                    float v4054 = mad(((v4037 * v4049) + 1.5f), 2.0f, -3.0f);
                                                    float v4055 = mad(((v4042 * v4049) + 1.5f), 2.0f, -3.0f);
                                                    float v4056 = -v4054;
                                                    float v4057 = -v4055;
                                                    bool v4058 = v4047 == 1u;
                                                    float v4059 = v4058 ? -1.0f : 1.0f;
                                                    bool v4060 = v4047 == 2u;
                                                    bool v4061 = v4047 == 3u;
                                                    bool v4062 = v4061 || v4060;
                                                    bool v4063 = v4047 == 4u;
                                                    bool v4064 = v4063 || v4062;
                                                    float v4065 = v4064 ? v4054 : v4059;
                                                    bool v4066 = v4047 == 5u;
                                                    float v4067 = v4066 ? v4056 : v4065;
                                                    float v4068 = v4060 ? 1.0f : v4057;
                                                    float v4069 = v4061 ? -1.0f : v4068;
                                                    float v4070 = v4058 ? v4054 : v4056;
                                                    float v4071 = v4060 ? v4055 : v4070;
                                                    float v4072 = v4061 ? v4057 : v4071;
                                                    float v4073 = v4063 ? 1.0f : v4072;
                                                    float4 v4075 = v3276.SampleLevel(smp4, float3(v4067, v4069, (v4066 ? -1.0f : v4073)), v3263);
                                                    float v4076 = v4075.x;
                                                    float v4077 = v4075.y;
                                                    float v4078 = v4075.z;
                                                    v4963 = v3656;
                                                    v4964 = v3662;
                                                    v4965 = v3661;
                                                    v4966 = v3660;
                                                    v4967 = v3699;
                                                    v4968 = v3911;
                                                    v4969 = v3910;
                                                    v4970 = v3753;
                                                    v4971 = v3751;
                                                    v4972 = v3841;
                                                    v4973 = v3752;
                                                    v4974 = v3837;
                                                    v4975 = v3840;
                                                    v4976 = v3844;
                                                    v4977 = v3833;
                                                    v4978 = v3907;
                                                    v4979 = v3908;
                                                    v4980 = v3909;
                                                    v4981 = v4076;
                                                    v4982 = v4077;
                                                    v4983 = v4078;
                                                    v4984 = v4017;
                                                    v4985 = v4018;
                                                    v4986 = v4019;
                                                }
                                                else
                                                {
                                                    v4963 = v3656;
                                                    v4964 = v3662;
                                                    v4965 = v3661;
                                                    v4966 = v3660;
                                                    v4967 = v3699;
                                                    v4968 = v3911;
                                                    v4969 = v3910;
                                                    v4970 = v3753;
                                                    v4971 = v3751;
                                                    v4972 = v3841;
                                                    v4973 = v3752;
                                                    v4974 = v3837;
                                                    v4975 = v3840;
                                                    v4976 = v3844;
                                                    v4977 = v3833;
                                                    v4978 = v3907;
                                                    v4979 = v3908;
                                                    v4980 = v3909;
                                                    v4981 = 1.0f;
                                                    v4982 = 1.0f;
                                                    v4983 = 1.0f;
                                                    v4984 = 1.0f;
                                                    v4985 = 1.0f;
                                                    v4986 = 1.0f;
                                                }
                                            }
                                        }
                                        else
                                        {
                                            float v3278 = v3242 * v3242;
                                            bool v3280 = 0.0f > v3266;
                                            uint v3283 = asuint((sqrt(abs(v3266))));
                                            float v3284 = (1.0f / v2779) * v3278;
                                            bool v3285 = v3278 == 0.0f;
                                            float v3286 = v3285 ? 0.0f : v3284;
                                            uint v3288 = v3283 ^ 2147483648u;
                                            float v3290 = v3204 * v3286;
                                            float v3292 = mad((asfloat((v3280 ? v3288 : v3283))), 0.5f, 0.5f);
                                            float v3293 = mad(asfloat(0x3c257eb5u), rsqrt(v3286), asfloat(0xbc257eb5u));
                                            uint v3298 = asuint(v2653 == 0x7fffffc0u ? lightPosition.x : lightPosition.w);
                                            float4 v3301 = t2_12.SampleLevel(v841, float2(v3292, (sqrt(saturate(v3293)))), 0.0f);
                                            float v3302 = v3301.x;
                                            float v3303 = v3301.y;
                                            float v3307 = f16tof32(v3298) * v2779;
                                            float v3310 = saturate((mad((-v3307), v3307, 1.0f)));
                                            float v3313 = ((v3310 * v3310) * v3182) * (saturate(mad(v3264, v2779, v3197)));
                                            float v3314 = v3290 * v3313;
                                            if (v1343)
                                            {
                                                float v3317 = -v885;
                                                float v3318 = -v884;
                                                float v3321 = -v886;
                                                float v3322 = mad(v3321, v2677, (mad(v3317, v2676, (v3318 * v2675))));
                                                float v3324 = mad(v3322, v3318, (-v2675));
                                                float v3326 = mad(v3322, v3317, (-v2676));
                                                float v3328 = mad(v3322, v3321, (-v2677));
                                                float v3331 = mad(v3328, v3328, (mad(v3326, v3326, (v3324 * v3324))));
                                                float v3334 = saturate((v3242 * rsqrt(v3331)));
                                                float v3335 = mad(v3334, v3324, v2675);
                                                float v3336 = mad(v3334, v3326, v2676);
                                                float v3337 = mad(v3334, v3328, v2677);
                                                float v3340 = mad(v3337, v3337, (mad(v3336, v3336, (v3335 * v3335))));
                                                float v3342 = rsqrt((max(v3340, asfloat(0x00800000u))));
                                                v3347 = (v3337 * v3342);
                                                v3348 = (v3336 * v3342);
                                                v3349 = (v3335 * v3342);
                                            }
                                            else
                                            {
                                                v3347 = v2783;
                                                v3348 = v2782;
                                                v3349 = v2784;
                                            }
                                            float v3354 = mad(v2677, v1877, (mad(v2676, v1875, (v2675 * v1876))));
                                            float v3355 = mad(v2695, v2783, (mad(v2693, v2782, (v2694 * v2784))));
                                            float v3357 = mad(v3354, v1876, (-v2675));
                                            float v3359 = mad(v3354, v1875, (-v2676));
                                            float v3361 = mad(v3354, v1877, (-v2677));
                                            float v3364 = mad(v3361, v3361, (mad(v3359, v3359, (v3357 * v3357))));
                                            float v3367 = saturate((v3242 * rsqrt(v3364)));
                                            float v3368 = mad(v3367, v3357, v2675);
                                            float v3369 = mad(v3367, v3359, v2676);
                                            float v3370 = mad(v3367, v3361, v2677);
                                            float v3373 = mad(v3370, v3370, (mad(v3369, v3369, (v3368 * v3368))));
                                            float v3374 = rsqrt(v3373);
                                            float v3375 = v3370 * v3374;
                                            bool v3376 = v3370 == 0.0f;
                                            float v3377 = v3376 ? 0.0f : v3375;
                                            float v3378 = v3374 * v3374;
                                            float v3379 = v3369 * v3374;
                                            bool v3380 = v3369 == 0.0f;
                                            float v3381 = v3380 ? 0.0f : v3379;
                                            float v3382 = v3368 * v3374;
                                            bool v3383 = v3368 == 0.0f;
                                            float v3384 = v3383 ? 0.0f : v3382;
                                            float v3385 = v3378 * v3313;
                                            float v3390 = mad(v3252, v2783, (mad(v3250, v2782, (v3251 * v2784))));
                                            float v3393 = mad((-v2701), v2783, (-(mad(v2702, v2782, (v2700 * v2784)))));
                                            if (v3254)
                                            {
                                                float v3396 = abs(v3390);
                                                float v3397 = abs(v3393);
                                                float v3398 = abs(v3355);
                                                bool v3399 = v3398 >= v3396;
                                                bool v3400 = v3398 >= v3397;
                                                bool v3401 = v3399 && v3400;
                                                bool v3402 = v3397 >= v3396;
                                                float v3403 = v3402 ? v3393 : v3390;
                                                float v3405 = (v3401 ? v3355 : v3403) * 2.0f;
                                                bool v3406 = v3355 < 0.0f;
                                                bool v3407 = v3390 < 0.0f;
                                                float v3408 = -v3390;
                                                float v3409 = -v3355;
                                                float v3410 = v3406 ? v3408 : v3390;
                                                float v3411 = v3407 ? v3355 : v3409;
                                                float v3412 = v3402 ? v3390 : v3411;
                                                float v3413 = v3401 ? v3410 : v3412;
                                                float v3415 = 1.0f / abs(v3405);
                                                bool v3416 = v3393 < 0.0f;
                                                float v3417 = -v3393;
                                                float v3418 = v3416 ? v3409 : v3355;
                                                float v3419 = v3402 ? v3418 : v3417;
                                                float v3420 = v3401 ? v3417 : v3419;
                                                uint v3421 = v3406 ? 5u : 4u;
                                                uint v3422 = v3416 ? 3u : 2u;
                                                uint v3423 = v3407 ? 1u : 0u;
                                                uint v3424 = v3402 ? v3422 : v3423;
                                                uint v3425 = v3401 ? v3421 : v3424;
                                                float v3430 = mad(((v3413 * v3415) + 1.5f), 2.0f, -3.0f);
                                                float v3431 = mad(((v3420 * v3415) + 1.5f), 2.0f, -3.0f);
                                                float v3432 = -v3430;
                                                float v3433 = -v3431;
                                                bool v3434 = v3425 == 1u;
                                                float v3435 = v3434 ? -1.0f : 1.0f;
                                                bool v3436 = v3425 == 2u;
                                                bool v3437 = v3425 == 3u;
                                                bool v3438 = v3437 || v3436;
                                                bool v3439 = v3425 == 4u;
                                                bool v3440 = v3439 || v3438;
                                                float v3441 = v3440 ? v3430 : v3435;
                                                bool v3442 = v3425 == 5u;
                                                float v3443 = v3442 ? v3432 : v3441;
                                                float v3444 = v3436 ? 1.0f : v3433;
                                                float v3445 = v3437 ? -1.0f : v3444;
                                                float v3446 = v3434 ? v3430 : v3432;
                                                float v3447 = v3436 ? v3431 : v3446;
                                                float v3448 = v3437 ? v3433 : v3447;
                                                float v3449 = v3439 ? 1.0f : v3448;
                                                float4 v3451 = v3275.SampleLevel(v841, float3(v3443, v3445, (v3442 ? -1.0f : v3449)), 0.0f);
                                                v3456 = v3451.x;
                                                v3457 = v3451.y;
                                                v3458 = v3451.z;
                                            }
                                            else
                                            {
                                                v3456 = 1.0f;
                                                v3457 = 1.0f;
                                                v3458 = 1.0f;
                                            }
                                            float v3459 = v3314 * v3303;
                                            float v3460 = v3314 * v3302;
                                            if (v3255)
                                            {
                                                float v3464 = -v2675;
                                                float v3465 = -v2676;
                                                float v3466 = -v2677;
                                                float v3470 = (v3242 * v3242) - v2779;
                                                float v3471 = mad((v2784 - v3384), v2650, v3384);
                                                float v3472 = mad((v2782 - v3381), v2650, v3381);
                                                float v3473 = mad((v2783 - v3377), v2650, v3377);
                                                float v3476 = mad(v3473, v2677, (mad(v3472, v2676, (v3471 * v2675))));
                                                float v3479 = v3476 - (sqrt(mad(v3476, v3476, v3470)));
                                                float v3480 = mad(v3479, v3471, v3464);
                                                float v3481 = mad(v3479, v3472, v3465);
                                                float v3482 = mad(v3479, v3473, v3466);
                                                float v3483 = abs(v3390);
                                                float v3484 = abs(v3393);
                                                float v3485 = abs(v3355);
                                                bool v3486 = v3485 >= v3483;
                                                bool v3487 = v3485 >= v3484;
                                                bool v3488 = v3486 && v3487;
                                                bool v3489 = v3484 >= v3483;
                                                bool v3490 = v3355 < 0.0f;
                                                bool v3491 = v3390 < 0.0f;
                                                float v3492 = -v3390;
                                                float v3493 = -v3355;
                                                float v3494 = v3490 ? v3492 : v3390;
                                                float v3495 = v3491 ? v3355 : v3493;
                                                float v3496 = v3489 ? v3390 : v3495;
                                                float v3497 = v3488 ? v3494 : v3496;
                                                bool v3498 = v3393 < 0.0f;
                                                float v3499 = -v3393;
                                                float v3500 = v3498 ? v3493 : v3355;
                                                float v3501 = v3489 ? v3500 : v3499;
                                                float v3502 = v3488 ? v3499 : v3501;
                                                float v3506 = mad(v3250, v3481, (v3251 * v3480));
                                                float v3507 = mad(v2702, v3481, (v2700 * v3480));
                                                float v3508 = mad(v2693, v3481, (v2694 * v3480));
                                                float v3509 = v3489 ? v3393 : v3390;
                                                float v3511 = (v3488 ? v3355 : v3509) * 2.0f;
                                                uint v3512 = v3490 ? 5u : 4u;
                                                uint v3513 = v3498 ? 3u : 2u;
                                                uint v3514 = v3491 ? 1u : 0u;
                                                uint v3515 = v3489 ? v3513 : v3514;
                                                uint v3516 = v3488 ? v3512 : v3515;
                                                float v3517 = mad(v3252, v3482, v3506);
                                                float v3518 = mad(v2701, v3482, v3507);
                                                float v3520 = 1.0f / abs(v3511);
                                                float v3521 = mad(v2695, v3482, v3508);
                                                float v3522 = 40.0f * v3242;
                                                float v3527 = mad(((v3497 * v3520) + 1.5f), 2.0f, -3.0f);
                                                float v3528 = mad(((v3502 * v3520) + 1.5f), 2.0f, -3.0f);
                                                float v3529 = -v3527;
                                                float v3530 = -v3528;
                                                bool v3531 = v3516 == 1u;
                                                float v3532 = v3531 ? -1.0f : 1.0f;
                                                bool v3533 = v3516 == 2u;
                                                bool v3534 = v3516 == 3u;
                                                bool v3535 = v3534 || v3533;
                                                bool v3536 = v3516 == 4u;
                                                bool v3537 = v3536 || v3535;
                                                float v3538 = v3537 ? v3527 : v3532;
                                                bool v3539 = v3516 == 5u;
                                                float v3540 = v3539 ? v3529 : v3538;
                                                float v3541 = v3533 ? 1.0f : v3530;
                                                float v3542 = v3534 ? -1.0f : v3541;
                                                float v3543 = v3531 ? v3527 : v3529;
                                                float v3544 = v3533 ? v3528 : v3543;
                                                float v3545 = v3534 ? v3530 : v3544;
                                                float v3546 = v3536 ? 1.0f : v3545;
                                                float4 v3548 = v3276.SampleLevel(smp4, float3(v3540, v3542, (v3539 ? -1.0f : v3546)), v3522);
                                                float v3549 = v3548.x;
                                                float v3550 = v3548.y;
                                                float v3551 = v3548.z;
                                                float v3552 = -v3517;
                                                float v3553 = -v3521;
                                                float v3554 = abs(v3517);
                                                float v3555 = abs(v3518);
                                                float v3556 = abs(v3521);
                                                bool v3557 = v3556 >= v3554;
                                                bool v3558 = v3556 >= v3555;
                                                bool v3559 = v3557 && v3558;
                                                bool v3560 = v3555 >= v3554;
                                                float v3561 = v3560 ? v3518 : v3552;
                                                float v3563 = (v3559 ? v3553 : v3561) * 2.0f;
                                                bool v3564 = v3553 < 0.0f;
                                                bool v3565 = v3552 < 0.0f;
                                                float v3566 = v3564 ? v3517 : v3552;
                                                float v3567 = v3565 ? v3553 : v3521;
                                                float v3568 = v3560 ? v3552 : v3567;
                                                float v3569 = v3559 ? v3566 : v3568;
                                                bool v3570 = v3518 < 0.0f;
                                                float v3571 = -v3518;
                                                float v3572 = v3570 ? v3521 : v3553;
                                                float v3573 = v3560 ? v3572 : v3571;
                                                float v3574 = v3559 ? v3571 : v3573;
                                                uint v3575 = v3564 ? 5u : 4u;
                                                uint v3576 = v3570 ? 3u : 2u;
                                                uint v3577 = v3565 ? 1u : 0u;
                                                uint v3578 = v3560 ? v3576 : v3577;
                                                uint v3579 = v3559 ? v3575 : v3578;
                                                float v3581 = 1.0f / abs(v3563);
                                                float v3586 = mad(((v3569 * v3581) + 1.5f), 2.0f, -3.0f);
                                                float v3587 = mad(((v3574 * v3581) + 1.5f), 2.0f, -3.0f);
                                                float v3588 = -v3586;
                                                float v3589 = -v3587;
                                                bool v3590 = v3579 == 1u;
                                                float v3591 = v3590 ? -1.0f : 1.0f;
                                                bool v3592 = v3579 == 2u;
                                                bool v3593 = v3579 == 3u;
                                                bool v3594 = v3593 || v3592;
                                                bool v3595 = v3579 == 4u;
                                                bool v3596 = v3595 || v3594;
                                                float v3597 = v3596 ? v3586 : v3591;
                                                bool v3598 = v3579 == 5u;
                                                float v3599 = v3598 ? v3588 : v3597;
                                                float v3600 = v3592 ? 1.0f : v3589;
                                                float v3601 = v3593 ? -1.0f : v3600;
                                                float v3602 = v3590 ? v3586 : v3588;
                                                float v3603 = v3592 ? v3587 : v3602;
                                                float v3604 = v3593 ? v3589 : v3603;
                                                float v3605 = v3595 ? 1.0f : v3604;
                                                float4 v3607 = v3276.SampleLevel(smp4, float3(v3599, v3601, (v3598 ? -1.0f : v3605)), v3263);
                                                float v3608 = v3607.x;
                                                float v3609 = v3607.y;
                                                float v3610 = v3607.z;
                                                v4631 = v3314;
                                                v4632 = v3460;
                                                v4633 = v3459;
                                                v4634 = v3347;
                                                v4635 = v3348;
                                                v4636 = v3385;
                                                v4637 = v3349;
                                                v4638 = v3381;
                                                v4639 = v3377;
                                                v4640 = v3384;
                                                v4641 = v3374;
                                                v4642 = v3456;
                                                v4643 = v3457;
                                                v4644 = v3458;
                                                v4645 = v3608;
                                                v4646 = v3609;
                                                v4647 = v3610;
                                                v4648 = v3549;
                                                v4649 = v3550;
                                                v4650 = v3551;
                                            }
                                            else
                                            {
                                                v4631 = v3314;
                                                v4632 = v3460;
                                                v4633 = v3459;
                                                v4634 = v3347;
                                                v4635 = v3348;
                                                v4636 = v3385;
                                                v4637 = v3349;
                                                v4638 = v3381;
                                                v4639 = v3377;
                                                v4640 = v3384;
                                                v4641 = v3374;
                                                v4642 = v3456;
                                                v4643 = v3457;
                                                v4644 = v3458;
                                                v4645 = 1.0f;
                                                v4646 = 1.0f;
                                                v4647 = 1.0f;
                                                v4648 = 1.0f;
                                                v4649 = 1.0f;
                                                v4650 = 1.0f;
                                            }
                                            v4963 = v2779;
                                            v4964 = v2783;
                                            v4965 = v2782;
                                            v4966 = v2784;
                                            v4967 = v4631;
                                            v4968 = v4632;
                                            v4969 = v4633;
                                            v4970 = v4634;
                                            v4971 = v4635;
                                            v4972 = v4636;
                                            v4973 = v4637;
                                            v4974 = v4638;
                                            v4975 = v4639;
                                            v4976 = v4640;
                                            v4977 = v4641;
                                            v4978 = v4642;
                                            v4979 = v4643;
                                            v4980 = v4644;
                                            v4981 = v4645;
                                            v4982 = v4646;
                                            v4983 = v4647;
                                            v4984 = v4648;
                                            v4985 = v4649;
                                            v4986 = v4650;
                                        }
                                    }
                                    float v5000 = asfloat(0x3b808081u) * (float(((asuint(v3203) >> 9u) & 0xffu)));
                                    float v5001 = mad(v5000, (-1.0f + v4984), 1.0f);
                                    float v5002 = mad(v5000, (-1.0f + v4985), 1.0f);
                                    float v5003 = mad(v5000, (-1.0f + v4986), 1.0f);
                                    uint v5008 = ((511u & lightHeader.x) << 4u) + ((v24 >> 20u) & 12u);
                                    float4 v5009 = asfloat(t2_4.Load4(v5008));
                                    float v5013 = v5009.w;
                                    float v5014 = v5009.x * v5013;
                                    float v5015 = v5009.y * v5013;
                                    float v5016 = v5009.z * v5013;
                                    if (v3254)
                                    {
                                        uint v5019 = v2625 & 16777215u;
                                        if (v5019 == 0u)
                                        {
                                            v5040 = v4978;
                                            v5041 = v4979;
                                            v5042 = v4980;
                                        }
                                        else
                                        {
                                            float v5022 = 1.0f - v4979;
                                            float v5029 = mad(asfloat(0x3b808081u), (float((v5019 >> 16u))), v5022);
                                            float v5030 = saturate(v5029);
                                            float v5031 = mad(asfloat(0x3b808081u), (float((v2625 & 255u))), v5022);
                                            float v5033 = mad(asfloat(0x3b808081u), (float(((v5019 >> 8u) & 0xffu))), v5022);
                                            v5040 = (saturate(v5031) * v4978);
                                            v5041 = (saturate(v5033) * v4978);
                                            v5042 = (v5030 * v4978);
                                        }
                                        float v5045 = mad(f16tof32(asuint(v3196)), v4963, v3178);
                                        float v5046 = saturate(v5045);
                                        float v5053 = (mad(v5046, (1.0f - v5040), v5040)) * v5014;
                                        float v5054 = (mad(v5046, (1.0f - v5041), v5041)) * v5015;
                                        float v5055 = (mad(v5046, (1.0f - v5042), v5042)) * v5016;
                                        v5057 = v5055;
                                        v5058 = v5054;
                                        v5059 = v5053;
                                    }
                                    else
                                    {
                                        v5057 = v5016;
                                        v5058 = v5015;
                                        v5059 = v5014;
                                    }
                                    float v5060 = sqrt(v2779);
                                    bool v5067 = 1u == ((lightType >> 18u) & 0x1u);
                                    float v5069 = 1.0f / (max(asfloat(0x38d1b717u), v2783));
                                    float v5071 = max(asfloat(0x3dcccccdu), (v5069 * v812));
                                    float v5072 = min(v5071, v5060);
                                    float v5073 = v1392 ? v5072 : v5060;
                                    bool v5074 = v5067 || v1392;
                                    float v5077 = v2545 * v5073;
                                    float v5078 = exp2((v2546 * v5073));
                                    float v5079 = v5074 ? v5078 : 1.0f;
                                    float v5080 = exp2((v2547 * v5073));
                                    float v5081 = v5074 ? v5080 : 1.0f;
                                    float v5082 = exp2(v5077);
                                    float v5083 = v5074 ? v5082 : 1.0f;
                                    bool v5084 = !v1392;
                                    if (v5067 ? v1392 : v5084)
                                    {
                                        v5111 = v5083;
                                        v5112 = v5081;
                                        v5113 = v5079;
                                    }
                                    else
                                    {
                                        float v5089 = max(0.0f, ((v5067 ? -1.0f : 1.0f) * v2783));
                                        if (v5067 ? false : v1392)
                                        {
                                            float v5095 = 1.0f - v5089;
                                            float v5096 = v5095 * v5095;
                                            float v5099 = mad(((v5096 * v5096) * v5095), asfloat(0xbf7ae148u), asfloat(0x3f7ae148u));
                                            v5101 = v5099;
                                        }
                                        else
                                        {
                                            v5101 = ((v5089 * v5089) * v5089);
                                        }
                                        float v5102 = v5101 * v5081;
                                        bool v5103 = v5101 == 0.0f;
                                        float v5105 = v5101 * v5079;
                                        float v5107 = v5101 * v5083;
                                        v5111 = (v5103 ? 0.0f : v5107);
                                        v5112 = (v5103 ? 0.0f : v5102);
                                        v5113 = (v5103 ? 0.0f : v5105);
                                    }
                                    float v5114 = -v885;
                                    float v5115 = v4966 - v884;
                                    float v5116 = v4976 - v884;
                                    float v5117 = v4974 - v885;
                                    float v5118 = v4965 - v885;
                                    float v5119 = v4975 - v886;
                                    float v5120 = v5115 * v5115;
                                    float v5121 = v5116 * v5116;
                                    float v5122 = v4964 - v886;
                                    float v5123 = v5112 * v5059;
                                    float v5124 = v5113 * v5058;
                                    float v5125 = mad(v5118, v5118, v5120);
                                    float v5126 = mad(v5117, v5117, v5121);
                                    float v5127 = v5111 * v5057;
                                    uint v5128 = (v3253 >> 16u) & 0xffu;
                                    float v5130 = (-v884) * v4973;
                                    float v5131 = mad(v5122, v5122, v5125);
                                    float v5132 = mad(v5119, v5119, v5126);
                                    float v5133 = asfloat(0x3b808081u) * v4969;
                                    float v5134 = float(v5128);
                                    float v5135 = v609 * v4966;
                                    float v5137 = rsqrt((max(v5131, asfloat(0x00800000u))));
                                    float v5138 = mad(v5114, v4971, v5130);
                                    float v5139 = v609 * v4976;
                                    float v5142 = (f16tof32((v2627 >> 16u))) * v4977;
                                    float v5143 = v5133 * v5134;
                                    float v5145 = rsqrt((max(v5132, asfloat(0x00800000u))));
                                    float v5146 = mad(v608, v4965, v5135);
                                    float v5147 = mad(v608, v4974, v5139);
                                    float v5149 = mad((-v886), v4970, v5138);
                                    float v5150 = v5137 * v5115;
                                    float v5151 = v5137 * v5118;
                                    float v5152 = mad(v610, v4964, v5146);
                                    float v5153 = mad(v610, v4975, v5147);
                                    float v5154 = v5145 * v5116;
                                    float v5156 = v5145 * v5117;
                                    float v5157 = v5145 * v5119;
                                    float v5164 = mad(v4964, (v5137 * v5122), mad(v4965, v5151, (v4966 * v5150)));
                                    float v5165 = mad(v610, v5157, (mad(v608, v5156, (v609 * v5154))));
                                    float v5166 = mad(v4975, v5157, (mad(v4974, v5156, (v4976 * v5154))));
                                    if (v3255)
                                    {
                                        float v5169 = v5123 * v5001;
                                        float v5170 = v5124 * v5002;
                                        float v5172 = v5123 * v4981;
                                        v5176 = (v5127 * v4983);
                                        v5177 = (v5124 * v4982);
                                        v5178 = (v5127 * v5003);
                                        v5179 = v5170;
                                        v5180 = v5169;
                                        v5181 = v5172;
                                    }
                                    else
                                    {
                                        v5176 = v5127;
                                        v5177 = v5124;
                                        v5178 = v5127;
                                        v5179 = v5124;
                                        v5180 = v5123;
                                        v5181 = v5123;
                                    }
                                    float v5182 = saturate(v5152);
                                    float v5183 = saturate(v5153);
                                    float v5184 = saturate(v5164);
                                    float v5185 = saturate(v5165);
                                    float v5186 = saturate(v5166);
                                    float v5188 = mad(asfloat(0x3e59999au), v5181, (asfloat(0x3f372474u) * v5177));
                                    float v5189 = mad(asfloat(0x3d93a92au), v5176, v5188);
                                    float v5193 = mad((v5189 - v5181), v1864, v5181);
                                    v5197 = v4967;
                                    v5198 = v4968;
                                    v5199 = (mad((v5189 - v5176), v1864, v5176));
                                    v5200 = (mad((v5189 - v5177), v1864, v5177));
                                    v5201 = v5178;
                                    v5202 = v4972;
                                    v5203 = v5142;
                                    v5204 = v5179;
                                    v5205 = v5180;
                                    v5206 = v5186;
                                    v5207 = v5143;
                                    v5208 = v5193;
                                    v5209 = v5183;
                                    v5210 = v5185;
                                    v5211 = v5149;
                                    v5212 = v5182;
                                    v5213 = v5184;
                                }
                                else
                                {
                                    v5197 = 0.0f;
                                    v5198 = 0.0f;
                                    v5199 = 0.0f;
                                    v5200 = 0.0f;
                                    v5201 = 0.0f;
                                    v5202 = 0.0f;
                                    v5203 = 0.0f;
                                    v5204 = 0.0f;
                                    v5205 = 0.0f;
                                    v5206 = 0.0f;
                                    v5207 = 0.0f;
                                    v5208 = 0.0f;
                                    v5209 = 0.0f;
                                    v5210 = 0.0f;
                                    v5211 = 0.0f;
                                    v5212 = 0.0f;
                                    v5213 = 0.0f;
                                }
                            }
                            else
                            {
                                v5197 = 0.0f;
                                v5198 = 0.0f;
                                v5199 = 0.0f;
                                v5200 = 0.0f;
                                v5201 = 0.0f;
                                v5202 = 0.0f;
                                v5203 = 0.0f;
                                v5204 = 0.0f;
                                v5205 = 0.0f;
                                v5206 = 0.0f;
                                v5207 = 0.0f;
                                v5208 = 0.0f;
                                v5209 = 0.0f;
                                v5210 = 0.0f;
                                v5211 = 0.0f;
                                v5212 = 0.0f;
                                v5213 = 0.0f;
                            }
                            if (0.0f < v5197)
                            {
                                float v5217 = 1.0f - v5212;
                                float v5218 = v2647 + v2647;
                                float v5219 = v5213 * v5213;
                                float v5220 = v5217 * v5217;
                                float v5221 = v5219 * v5218;
                                float v5222 = v5220 * v5220;
                                float v5223 = v5222 * v5217;
                                float v5227 = mad((mad(v5219, v5218, -1.0f) * v2550), v5223, mad(v5222, v5217, v2550));
                                float v5228 = mad(v2647, 0.5f, -1.0f);
                                float v5229 = v2534 ? -0.5f : v5228;
                                float v5232 = mad(v5223, v5229, 1.0f) * mad(v5229, v2550, 1.0f);
                                float v5233 = mad(asfloat(0xbddc2d7du), v2647, asfloat(0x3ea2f983u));
                                float v5235 = v5233 * mad(v5227, v5221, v5232);
                                if (v2532 && v1343)
                                {
                                    float v5240 = exp2(v2537);
                                    float v5241 = v2533 * v5232;
                                    float v5242 = v5235 * v1385;
                                    float v5246 = 1.5f * (log2(mad(v2541, v5211, v2542)));
                                    float v5249 = -1.0f + exp2(v2536);
                                    float v5253 = mad((-1.0f + exp2(v2535)), v1878, 1.0f);
                                    float v5255 = v5241 * (mad(v2544, (1.0f / exp2(v5246)), 2.0f));
                                    float v5257 = v5255 * (mad((-1.0f + v5240), v1878, 1.0f));
                                    v5261 = v5242;
                                    v5262 = (v5255 * v5253);
                                    v5263 = (v5255 * mad(v5249, v1878, 1.0f));
                                    v5264 = v5257;
                                }
                                else
                                {
                                    v5261 = v5235;
                                    v5262 = 0.0f;
                                    v5263 = 0.0f;
                                    v5264 = 0.0f;
                                }
                                float v5265 = v2647 * v2647;
                                float v5273 = v5210 * v2647;
                                float v5274 = sqrt((mad((v5209 * v5209), (mad((-v2647), v2647, 1.0f)), v5265)));
                                float v5279 = (1.0f / mad(v5274, v1389, (v5209 * v2648))) * 0.5f;
                                float v5280 = v2647 * (1.0f / mad(v5273, v5273, (mad((-v5210), v5210, 1.0f))));
                                bool v5281 = v2530 ? false : v561;
                                float v5284 = mad(asfloat(0xbfe26b52u), (mad((-v5206), v5206, 1.0f)), 1.0f);
                                float v5286 = sqrt(max(0.0f, v5284));
                                float v5288 = asfloat(0x3a83126fu) + v5206;
                                float v5289 = 1.0f - (v5281 ? v5286 : v5206);
                                float v5290 = 0.25f * v5203;
                                float v5291 = mad(3.0f, v2647, v5203);
                                float v5292 = v5280 * v5280;
                                float v5293 = v5288 * v5265;
                                float v5294 = v5289 * v5289;
                                float v5295 = asfloat(0x3ea2f983u) * v5209;
                                float v5296 = v5261 * v5198;
                                float v5297 = v5264 * v5207;
                                float v5298 = mad(v5290, v5291, v5293);
                                float v5299 = v5294 * v5294;
                                float v5300 = v5292 * v5295;
                                float v5301 = v5263 * v5207;
                                float v5302 = v5262 * v5207;
                                float v5303 = v5208 * v5202;
                                float v5304 = v5299 * v5289;
                                float v5305 = 1.0f / v5298;
                                float v5306 = v5300 * v5279;
                                float v5307 = v5200 * v5202;
                                float v5308 = mad(v5304, v2540, v1431);
                                float v5309 = mad(v5304, v2539, v1433);
                                float v5310 = mad(v5304, v2538, v1432);
                                float v5311 = 1.0f - v5308;
                                float v5312 = v5293 * v5305;
                                bool v5313 = v5293 == 0.0f;
                                float v5314 = v5313 ? 0.0f : v5312;
                                float v5315 = 1.0f - v5309;
                                float v5316 = 1.0f - v5310;
                                float v5317 = v5199 * v5202;
                                float v5318 = mad(v5296, v5311, v5297);
                                float v5319 = v5306 * v5314;
                                float v5320 = asfloat(0x3da2f983u) * v5197;
                                float v5321 = mad(v5296, v5315, v5301);
                                float v5322 = mad(v5296, v5316, v5302);
                                float v5323 = mad(v5318, v5205, v2605);
                                float v5324 = v5303 * v5319;
                                float v5325 = v5307 * v5319;
                                float v5326 = v5317 * v5319;
                                float v5327 = mad(v5321, v5204, v2603);
                                float v5328 = mad(v5322, v5201, v2602);
                                float v5329 = mad(v5324, v5308, v2599);
                                float v5330 = mad(v5325, v5309, v2601);
                                float v5331 = mad(v5326, v5310, v2600);
                                float v5332 = mad(v5320, v5205, v2606);
                                float v5333 = mad(v5320, v5204, v2607);
                                float v5334 = mad(v5320, v5201, v2604);
                                v5336 = v5329;
                                v5337 = v5331;
                                v5338 = v5330;
                                v5339 = v5328;
                                v5340 = v5327;
                                v5341 = v5334;
                                v5342 = v5323;
                                v5343 = v5332;
                                v5344 = v5333;
                            }
                            else
                            {
                                v5336 = v2599;
                                v5337 = v2600;
                                v5338 = v2601;
                                v5339 = v2602;
                                v5340 = v2603;
                                v5341 = v2604;
                                v5342 = v2605;
                                v5343 = v2606;
                                v5344 = v2607;
                            }
                        }
                        else
                        {
                            v5336 = v2599;
                            v5337 = v2600;
                            v5338 = v2601;
                            v5339 = v2602;
                            v5340 = v2603;
                            v5341 = v2604;
                            v5342 = v2605;
                            v5343 = v2606;
                            v5344 = v2607;
                        }
                        uint v5345 = v2610 ^ v2598;
                        bool v5346 = v2598 == v2610;
                        uint v5347 = v2597 + 1u;
                        bool v5348 = v5347 >= 128u;
                        if (v5346 || v5348)
                        {
                            break;
                        }
                        else
                        {
                            v2597 = v5347;
                            v2598 = v5345;
                            v2599 = v5336;
                            v2600 = v5337;
                            v2601 = v5338;
                            v2602 = v5339;
                            v2603 = v5340;
                            v2604 = v5341;
                            v2605 = v5342;
                            v2606 = v5343;
                            v2607 = v5344;
                            continue;
                        }
                    }
                    v5353 = v5336;
                    v5354 = v5337;
                    v5355 = v5338;
                    v5356 = v5339;
                    v5357 = v5340;
                    v5358 = v5341;
                    v5359 = v5342;
                    v5360 = v5343;
                    v5361 = v5344;
                }
                if (v2564 == v2514)
                {
                    break;
                }
                else
                {
                    uint v5364 = v2564 + 1u;
                    uint v5365 = v2554 + 1u;
                    if (v5365 < 128u)
                    {
                        v2554 = v5365;
                        v2555 = v5353;
                        v2556 = v5354;
                        v2557 = v5355;
                        v2558 = v5356;
                        v2559 = v5357;
                        v2560 = v5358;
                        v2561 = v5359;
                        v2562 = v5360;
                        v2563 = v5361;
                        v2564 = v5364;
                        continue;
                    }
                    else
                    {
                        discard;
                        return output;
                    }
                }
            }
            uint v5368 = asuint(v2542);
            uint v5369 = asuint(v2544);
            v5372 = v5353;
            v5373 = v5354;
            v5374 = v5355;
            v5375 = v5356;
            v5376 = v5357;
            v5377 = v5358;
            v5378 = v5359;
            v5379 = v5360;
            v5380 = v5361;
            v5381 = v5368;
            v5382 = v5369;
        }
        else
        {
            v5372 = v2400;
            v5373 = v2401;
            v5374 = v2402;
            v5375 = v2403;
            v5376 = v2404;
            v5377 = v2405;
            v5378 = v2406;
            v5379 = v2407;
            v5380 = v2408;
            v5381 = v2409;
            v5382 = v1386;
        }
    }
    uint v5383 = uint(v11);
    uint v5384 = uint(v13);
    SamplerState v5388 = SamplerDescriptorHeap[64u];
    float v5389 = saturate(v1291);
    bool v5390 = !(0.0f < v812);
    bool v5391 = v5390 ? false : v561;
    float v5393 = mad(v5389, asfloat(0xbea8f5c4u), asfloat(0x3faa3d71u));
    float v5396 = mad((-(v5393 * v5393)), (1.0f - v1391), 1.0f);
    float v5398 = sqrt(max(0.0f, v5396));
    float v5400 = v1880 - v1433;
    uint v5402 = asuint((v1880 - v1432));
    float4 v5403 = t2_34.SampleLevel(v5388, float2((v5391 ? v5398 : v1389), v1342), 0.0f);
    float v5404 = v5403.x;
    float v5405 = v5403.y;
    float v5406 = v5403.z;
    uint v5409 = 12616645u * (v5384 & 16777215u) + 1013904223u;
    uint v5411 = 12616645u * (v5383 & 16777215u) + 1013904223u;
    uint v5413 = 1013904223u + ((v1520 & 16777215u) * 12616645u);
    uint v5415 = (v24 >> 24u) & 12u;
    float v5417 = asfloat(t2_2.Load((1292u + v5415)));
    float v5418 = v5417;
    uint v5420 = v5413 & 16777215u;
    uint v5421 = (v5411 & 16777215u) * v5420 + v5409;
    uint2 v5423 = t2_2.Load2((1032u + v5415));
    uint v5424 = v5423.x;
    uint v5425 = v5423.y;
    uint v5426 = v5421 & 16777215u;
    uint v5427 = v5426 * v5420 + v5411;
    uint v5428 = v5421 >> 12u;
    uint v5430 = v5426 * (v5427 & 16777215u) + v5413;
    uint v5431 = v5427 >> 12u;
    float v5433 = asfloat(t2_2.Load((1000u + v5415)));
    float v5434 = v5433;
    uint v5435 = v5428 ^ v5421;
    float4 v5437 = asfloat(t2_2.Load4((1200u + v5415)));
    float v5438 = v5437.x;
    float v5439 = v5437.y;
    float v5441 = v5437.w;
    uint v5442 = v5430 >> 12u;
    uint v5443 = v5431 ^ v5427;
    uint v5445 = (v24 >> 4u) & 12u;
    uint v5447 = t1_131.Load((52u + v5445));
    uint v5448 = v5447;
    uint v5449 = v5442 ^ v5430;
    uint v5451 = v5449 & 16777215u;
    float v5453 = 1.0f / float(v5425);
    uint v5454 = asuint(v5453);
    uint v5455 = (v5443 * v5451 + v5435) & 16777215u;
    float v5457 = float(v5424);
    uint v5459 = asuint(mad(v5418, v698, v5437.z));
    uint v5460 = (v5455 * v5451 + v5443) & 16777215u;
    uint v5461 = v5455 * v5460 + v5449;
    float v5462 = float(v5455);
    float v5463 = 1.0f / v5457;
    uint v5465 = asuint(mad(v5441, v854, v5439));
    uint v5469 = asuint(mad(v5441, v862, v5438));
    float v5470 = float((16777215u & v5461));
    float v5471 = asfloat(0x33000000u) * float(v5460);
    uint v5472 = asuint(v5471);
    float v5473 = mad(asfloat(0xb3000000u), v5462, -0.0f);
    float v5474 = mad(v5473, v5463, 1.0f);
    float v5477 = mad((-v5471), v5463, 1.0f);
    float v5478 = mad(asfloat(0xb3000000u), v5470, -0.0f);
    float v5479 = mad(v5478, v5453, 1.0f);
    float v5480 = mad(v5404, v5400, (v5405 * v1433));
    uint lastProbe = t2_2.Load(1836u + v5415) - 1u;
    v5482 = 0u;
    v5483 = 0u;
    v5484 = v5459;
    v5485 = v5465;
    v5486 = v5469;
    v5487 = v5402;
    v5488 = v5454;
    v5489 = v5472;
    v5490 = v5381;
    v5491 = v5382;
    v5492 = true;
    v5493 = true;
    [loop] while (true)
    {
        // Select the reflection probe with the original 128-iteration limit.
        v5494 = asfloat(v5486);
        bool v5496 = abs(v5494) > v5474;
        v5497 = asfloat(v5485);
        bool v5499 = abs(v5497) > v5477;
        v5500 = asfloat(v5484);
        bool v5502 = abs(v5500) > v5479;
        uint v5503 = 2147483647u & v5486;
        v5504 = v5492 ? v5503 : v5488;
        uint v5505 = 2147483647u & v5485;
        v5506 = v5492 ? v5505 : v5489;
        uint v5507 = 2147483647u & v5484;
        v5508 = v5492 ? v5507 : v5490;
        bool v5509 = v5499 || v5496;
        bool v5510 = v5502 || v5509;
        if (v5510 && v5492)
        {
            bool v5519 = lastProbe > v5483;
            v5522 = (v5519 ? 0xffffffffu : 0u);
        }
        else
        {
            v5522 = (v5492 ? 0u : v5491);
        }
        v5523 = v5492 ? v5483 : v5487;
        bool v5524 = 0xffffffffu == v5522;
        bool v5525 = !v5492;
        bool v5526 = v5524 || v5525;
        if (v5493 && v5526)
        {
            uint v7478 = v5483 + 1u;
            uint v7479 = v7478 << 4u;
            uint v7482 = 0x7fffffc0u - v5415;
            float4 v7485 = asfloat(t2_2.Load4(((min((v7479 + 1200u), v7482)) + v5415)));
            float v7489 = v7485.w;
            float v7492 = asfloat(t2_2.Load((min((v7479 + 1292u), v7482) + v5415)));
            bool v7494 = v5524 && v5492;
            float v7495 = mad(v7489, v862, v7485.x);
            uint v7497 = asuint((v7494 ? v7495 : v5494));
            float v7498 = mad(v7489, v854, v7485.y);
            uint v7500 = asuint((v7494 ? v7498 : v5497));
            float v7501 = mad(v7492, v698, v7485.z);
            uint v7503 = asuint((v7494 ? v7501 : v5500));
            uint v7504 = v5482 + 1u;
            if (v7504 < 128u)
            {
                v5482 = v7504;
                v5483 = v7478;
                v5484 = v7503;
                v5485 = v7500;
                v5486 = v7497;
                v5487 = v5523;
                v5488 = v5504;
                v5489 = v5506;
                v5490 = v5508;
                v5491 = v5522;
                v5492 = v7494;
                v5493 = v5526;
                continue;
            }
            else
            {
                discard;
                return output;
            }
        }
        else
        {
            break;
        }
    }
    float v5529 = v1880 - v1432;
    float v5530 = float(v5425);
    float v5531 = float(v5424);
    float v5538 = v610 - v886;
    bool v5539 = v264.x > 0.0f;
    float v5540 = v5434 * (v609 - v884);
    float v5543 = v1880 - v1431;
    float v5544 = v5405 * v1431;
    float v5545 = (v5404 * v5529) + (v5405 * v1432);
    float v5546 = mad(v5494, 0.5f, 0.5f);
    float v5547 = v5434 * v5538;
    float v5548 = mad(v5497, 0.5f, 0.5f);
    float v5549 = mad(v5500, 0.5f, 0.5f);
    float v5550 = float(v5523);
    float v5551 = mad(v5404, v5543, v5544);
    uint v5552 = v5448 & 8191u;
    float v5553 = mad(v5531, v5546, -0.5f);
    uint v5554 = v5539 ? 8190u : v5552;
    float v5555 = mad(v5531, v5548, -0.5f);
    uint v5556 = uint(v5550);
    float v5557 = mad(v5530, v5549, -0.5f);
    float v5558 = v608 - v885;
    bool v5563 = abs(v872) > 0.0f;
    float v5564 = frac(v5553);
    bool v5565 = v5564 >= 1.0f;
    float v5566 = v5565 ? asfloat(0x3f7fffffu) : v5564;
    float v5567 = frac(v5555);
    bool v5568 = v5567 >= 1.0f;
    float v5569 = v5568 ? asfloat(0x3f7fffffu) : v5567;
    float v5570 = frac(v5557);
    bool v5571 = v5570 >= 1.0f;
    float v5572 = v5571 ? asfloat(0x3f7fffffu) : v5570;
    float v5577 = max((max(asfloat(v5504), asfloat(v5506))), asfloat(v5508));
    float v5578 = v5434 * v5558;
    float v5579 = 1.0f - v5572;
    uint v5580 = lastProbe;
    bool v5581 = v5580 == v5556;
    float v5582 = v5581 ? v5577 : 0.0f;
    if (!(1.0f > v5582))
    {
        v6024 = 0u;
        v6025 = 0u;
        v6026 = 0u;
        v6027 = 0u;
        v6028 = 0u;
        v6029 = 0u;
        v6030 = 0u;
    }
    else
    {
        float v5585 = floor(v5553);
        float v5586 = floor(v5555);
        float v5587 = floor(v5557);
        float v5588 = 1.0f - v5566;
        float v5589 = 1.0f - v5569;
        uint v5590 = WaveGetLaneIndex();
        uint v5591 = uint(int(v5585));
        uint v5592 = uint(int(v5586));
        float v5593 = asfloat(0x3f5bab79u) * v608;
        uint v5594 = uint(int(v5587));
        uint v5595 = v1520 + v5590;
        float v5596 = asfloat(0x3f5bab79u) * v609;
        float v5597 = v5593 * v610;
        float v5598 = v5593 * v609;
        uint v5599 = 1u & v5595;
        uint v5600 = (v5595 >> 1u) & 0x1u;
        float v5601 = v610 * v610;
        uint v5602 = v5599 + v5591;
        float v5603 = v609 * v609;
        uint v5604 = v5600 + v5592;
        bool v5605 = 1u == v5599;
        float v5606 = mad(v5601, asfloat(0x3f3e3d6fu), asfloat(0xbe7da73eu));
        bool v5607 = 8191u != v5554;
        float v5610 = float(v5604);
        uint v5611 = v5604 | v5602;
        float v5612 = asfloat(0x3f82fc67u) * v609;
        float v5613 = asfloat(0x3edbab79u) * (mad(v608, v608, (-v5603)));
        float v5614 = float(v5602);
        float v5615 = asfloat(0x3f82fc67u) * v610;
        float v5616 = asfloat(0x3f82fc67u) * v608;
        float v5617 = v5596 * v610;
        float v5618 = 0.5f + v5610;
        float v5619 = 0.5f + v5614;
        uint v5620 = v5556 << 4u;
        float v5622 = (-v862) - v5578;
        float v5624 = (-v854) - v5540;
        float v5626 = (-v698) - v5547;
        float v5627 = v5563 ? 1.0f : 0.0f;
        float v5628 = 1.0f - v5627;
        uint v5629 = 1040u + v5620;
        bool v5630 = v5554 == 8190u;
        bool v5631 = 1u == v5600;
        float v5633 = v5605 ? v5566 : v5588;
        float v5634 = (v5631 ? v5569 : v5589) * v5633;
        uint v5638 = v5425 * v5604;
        uint v5640 = (v5425 * v5602) * v5424;
        uint v5641 = ((v5424 * v5556) * v5424) * v5425;
        float v5644 = mad((v5618 * v5463), 2.0f, -1.0f);
        float v5645 = mad((v5619 * v5463), 2.0f, -1.0f);
        uint v5646 = 0x7fffffc0u - v5415;
        uint v5648 = min(v5629, v5646) + v5415;
        uint v5651 = (min((v5620 + 1132u), v5646)) + v5415;
        uint v5653 = 8u + (v24 & 12u);
        uint v5654 = 1360u + v5415;
        uint v5657 = (v24 >> 18u) & 12u;
        v5659 = 0u;
        v5660 = 0u;
        v5661 = 0u;
        v5662 = 0u;
        v5663 = 0u;
        v5664 = 0u;
        v5665 = 0u;
        v5666 = 0u;
        [loop] while (true)
        {
            uint v5667 = v5659 + v5594;
            bool v5669 = int(0xffffffffu) < int((v5611 | v5667));
            if (v5669)
            {
                uint3 probeLayout = t2_2.Load3(v5415 + 1416u);
                uint2 v5672 = probeLayout.yz;
                uint v5673 = v5672.x;
                bool v5675 = int(v5673) <= int(v5602);
                bool v5676 = int(v5673) <= int(v5604);
                bool v5677 = int(v5672.y) <= int(v5667);
                bool v5678 = v5676 || v5675;
                if (v5677 || v5678)
                {
                    v6012 = v5660;
                    v6013 = v5661;
                    v6014 = v5662;
                    v6015 = v5663;
                    v6016 = v5664;
                    v6017 = v5665;
                    v6018 = v5666;
                }
                else
                {
                    uint v5684 = min((((v5638 + v5667) + v5640) + v5641), 134217727u);
                    float4 v5685 = t2_15.Load(v5684);
                    uint v5687 = asuint(v5685.x);
                    bool v5688 = 0xffffffffu == v5687;
                    bool v5690 = 1u == ((v5687 >> 29u) & 0x1u);
                    if (v5690 || v5688)
                    {
                        v5978 = 0.0f;
                        v5979 = 0.0f;
                        v5980 = 0.0f;
                        v5981 = 0.0f;
                        v5982 = 0.0f;
                        v5983 = 0.0f;
                        v5984 = 0.0f;
                    }
                    else
                    {
                        uint v5694 = 131071u & v5687;
                        uint v5696 = 4u & (v5687 >> 29u);
                        float v5698 = (0.5f + float(v5667)) * v5453;
                        float4 v5699 = asfloat(t2_2.Load4(v5648));
                        float v5700 = v5699.x;
                        float v5701 = v5699.y;
                        float v5702 = v5699.z;
                        float v5703 = v5699.w;
                        float v5704 = asfloat(t2_2.Load(v5651));
                        float v5705 = v5704;
                        uint v5706 = v5694 >> 7u;
                        float v5707 = asfloat(t1_129.Load(v5653));
                        float v5708 = v5707;
                        float2 v5709 = asfloat(t2_2.Load2(v5654));
                        float v5710 = v5709.x;
                        float v5711 = v5709.y;
                        uint v5713 = probeLayout.x;
                        uint v5714 = v5694 * 56u;
                        uint4 v5716 = t2_5.Load4((v5714 + v5657));
                        uint v5717 = v5716.x;
                        uint v5718 = v5716.y;
                        uint v5719 = v5716.z;
                        uint v5720 = v5716.w;
                        uint v5721 = v5713 + 2u;
                        float v5722 = float(v5713);
                        uint v5724 = 1u + (v5721 * v5706);
                        float v5725 = mad(v5703, v5644, v5701);
                        float v5727 = mad(v5703, v5645, v5700);
                        float v5728 = v5624 + v5725;
                        float v5729 = mad(v5705, mad(v5698, 2.0f, -1.0f), v5702);
                        float v5730 = v5622 + v5727;
                        float v5731 = v5725 - v854;
                        float v5733 = v5626 + v5729;
                        float v5735 = mad(v5733, v5733, (mad(v5730, v5730, (v5728 * v5728))));
                        float v5736 = rsqrt(v5735);
                        float v5737 = -v5736;
                        float v5738 = v5728 * v5737;
                        bool v5739 = v5728 == 0.0f;
                        float v5740 = v5739 ? 0.0f : v5738;
                        uint v5741 = asuint(v5740);
                        float v5742 = v5730 * v5737;
                        bool v5743 = v5730 == 0.0f;
                        float v5744 = v5743 ? 0.0f : v5742;
                        uint v5745 = asuint(v5744);
                        float v5746 = v5733 * v5736;
                        bool v5747 = v5733 == 0.0f;
                        float v5748 = v5747 ? 0.0f : v5746;
                        float v5749 = abs(v5744);
                        float v5750 = abs(v5740);
                        float v5751 = max(v5749, v5750);
                        float v5752 = min(v5749, v5750);
                        bool v5755 = v5749 < v5750;
                        uint v5756 = 2147483648u & v5741;
                        uint v5758 = 2147483648u & v5745;
                        float v5759 = sqrt((1.0f - abs(v5748)));
                        float v5761 = v5752 * (1.0f / (asfloat(0x1f800000u) + v5751));
                        bool v5762 = v5752 == 0.0f;
                        float v5763 = v5762 ? 0.0f : v5761;
                        float v5764 = mad(v5763, asfloat(0xbccdf082u), asfloat(0x3d2ba368u));
                        float v5765 = mad(v5764, v5763, asfloat(0x3db4962eu));
                        float v5766 = mad(v5765, v5763, asfloat(0xbe7d450eu));
                        float v5767 = mad(v5766, v5763, asfloat(0x3bc9c25au));
                        float v5768 = mad(v5767, v5763, asfloat(0x3f22dfbeu));
                        float v5770 = mad((-v5768), v5763, asfloat(0x3f7fffbcu));
                        float v5771 = mad(v5768, v5763, asfloat(0x36887c4bu));
                        uint v5773 = (v5687 >> 17u) & 0xfffu;
                        bool v5774 = -0.0f < v5748;
                        uint v5775 = v5721 * (127u & v5687);
                        float v5776 = v5755 ? v5770 : v5771;
                        float v5777 = -v5776;
                        float v5778 = mad(v5759, v5777, v5759);
                        uint v5779 = asuint(v5778);
                        uint v5781 = asuint((v5776 * v5759));
                        uint v5783 = asuint(mad(v5777, v5759, 1.0f));
                        uint4 v5786 = t2_5.Load4(((v5714 + 16u) + v5657));
                        uint v5787 = v5786.x;
                        uint v5788 = v5786.y;
                        uint v5789 = v5786.z;
                        uint v5790 = v5786.w;
                        uint v5792 = asuint((1.0f - v5778));
                        float v5797 = float((1u + v5775));
                        float v5799 = float(v5724);
                        float v5800 = asfloat(((v5774 ? v5783 : v5779) ^ v5758));
                        float v5801 = mad(v5800, 0.5f, 0.5f);
                        float v5802 = asfloat(((v5774 ? v5792 : v5781) ^ v5756));
                        float v5803 = mad(v5802, 0.5f, 0.5f);
                        uint4 v5806 = t2_5.Load4(((v5714 + 32u) + v5657));
                        uint v5807 = v5806.x;
                        uint v5808 = v5806.y;
                        uint v5809 = v5806.z;
                        uint v5810 = v5806.w;
                        float v5814 = v5711 * mad(v5803, v5722, v5799);
                        float4 v5815 = t2_13.GatherRed(v5388, float2((v5710 * mad(v5801, v5722, v5797)), v5814));
                        float v5816 = v5815.x;
                        float v5817 = v5815.y;
                        float v5818 = v5815.z;
                        float v5819 = v5815.w;
                        uint2 v5822 = t2_5.Load2(((v5714 + 48u) + v5657));
                        uint v5823 = v5822.x;
                        uint v5824 = v5822.y;
                        float v5827 = (f16tof32((v5717 >> 16u))) * asfloat(0x3f62dfcfu);
                        float v5829 = f16tof32(v5717) * asfloat(0x3f62dfcfu);
                        float v5831 = f16tof32(v5718) * asfloat(0x3f62dfcfu);
                        float v5834 = mad((f16tof32((v5718 >> 16u))), v5616, v5829);
                        float v5837 = mad((f16tof32((v5719 >> 16u))), v5612, v5827);
                        float v5839 = mad(f16tof32(v5720), v5612, v5831);
                        float v5841 = mad(f16tof32(v5719), v5612, v5834);
                        float v5844 = mad((f16tof32((v5720 >> 16u))), v5616, v5837);
                        float v5845 = v5727 - v862;
                        float v5847 = v5729 - v698;
                        float v5849 = mad(v5847, v5847, (mad(v5845, v5845, (v5731 * v5731))));
                        float v5856 = mad((f16tof32((v5787 >> 16u))), v5615, v5844);
                        float v5859 = mad((f16tof32((v5788 >> 16u))), v5616, (mad(f16tof32(v5788), v5615, v5839)));
                        float v5862 = mad((f16tof32((v5789 >> 16u))), v5597, v5856);
                        float v5864 = mad(f16tof32(v5789), v5597, (mad(f16tof32(v5787), v5615, v5841)));
                        float v5866 = rsqrt((max(v5849, asfloat(0x00800000u))));
                        float v5868 = mad(f16tof32(v5790), v5597, v5859);
                        float v5871 = mad((f16tof32((v5790 >> 16u))), v5613, v5864);
                        float v5872 = sqrt(v5735);
                        float v5875 = mad((f16tof32((v5807 >> 16u))), v5617, v5862);
                        float v5883 = mad((f16tof32((v5808 >> 16u))), v5613, v5875);
                        float v5885 = mad(f16tof32(v5809), v5598, (mad(f16tof32(v5807), v5617, v5871)));
                        float v5887 = mad(f16tof32(v5810), v5598, (mad(f16tof32(v5808), v5617, v5868)));
                        float v5888 = (v5866 * v5731) * v609;
                        float v5891 = mad((f16tof32((v5809 >> 16u))), v5598, v5883);
                        float v5894 = mad((f16tof32((v5810 >> 16u))), v5613, v5887);
                        float v5895 = max(0.0f, v5819);
                        float v5896 = max(0.0f, v5818);
                        float v5897 = max(0.0f, v5817);
                        float v5898 = max(0.0f, v5816);
                        float v5900 = mad(f16tof32(v5824), v5606, v5894);
                        bool v5901 = v5895 >= v5872;
                        bool v5902 = v5896 >= v5872;
                        bool v5903 = v5897 >= v5872;
                        bool v5904 = v5898 >= v5872;
                        float v5905 = v5866 * v5845;
                        float v5908 = mad((f16tof32((v5823 >> 16u))), v5606, v5891);
                        float v5911 = mad(v5801, v5722, -0.5f);
                        float v5912 = max(0.0f, (mad(f16tof32(v5823), v5606, v5885)));
                        float v5913 = max(0.0f, v5908);
                        float v5914 = max(0.0f, v5900);
                        float v5915 = mad(v5905, v608, v5888);
                        float v5916 = v5866 * v5847;
                        float v5917 = frac(v5911);
                        bool v5918 = v5917 >= 1.0f;
                        float v5919 = v5918 ? asfloat(0x3f7fffffu) : v5917;
                        float v5921 = v5904 ? 1.0f : 0.0f;
                        float v5922 = (v5903 ? 1.0f : 0.0f) - v5921;
                        float v5924 = v5901 ? 1.0f : 0.0f;
                        float v5925 = (v5902 ? 1.0f : 0.0f) - v5924;
                        float v5926 = v5708 * v5912;
                        float v5927 = mad(v5916, v610, v5915);
                        float v5928 = v5708 * v5914;
                        float v5929 = v5708 * v5913;
                        float v5930 = mad(v5803, v5722, -0.5f);
                        float v5931 = mad(v5925, v5919, v5924);
                        float v5932 = mad(v5919, v5922, v5921);
                        bool v5934 = 0u == v5696;
                        uint v5936 = v5934 ? v5773 : 8189u;
                        float v5937 = max(0.0f, (asfloat(0x3f4ccccdu) * (0.25f + v5927)));
                        float v5938 = frac(v5930);
                        bool v5939 = v5938 >= 1.0f;
                        float v5941 = v5932 - v5931;
                        float v5942 = v5708 * v5831;
                        float v5943 = mad(v5941, (v5939 ? asfloat(0x3f7fffffu) : v5938), v5931);
                        float v5944 = v5708 * v5827;
                        float v5945 = v5708 * v5829;
                        float v5947 = max(0.0f, v5943) * v5937;
                        if (v5607)
                        {
                            bool v5956 = v5554 == v5936;
                            float v5958 = v5947 * (v5956 ? 1.0f : 0.0f);
                            v5961 = (v5630 ? v5947 : v5958);
                        }
                        else
                        {
                            bool v5949 = 0u != v5936;
                            bool v5950 = 8189u != v5936;
                            bool v5951 = v5950 && v5949;
                            float v5952 = v5947 * v5627;
                            float v5953 = v5947 * v5628;
                            v5961 = (v5951 ? v5952 : v5953);
                        }
                        float v5968 = exp2((log2(v5926) * 0.5f));
                        float v5969 = exp2((log2(v5929) * 0.5f));
                        bool v5972 = asfloat(0x3e4ccccdu) > v5961;
                        float v5974 = (asfloat(0x41c7ffffu) * (v5961 * v5961)) * v5961;
                        float v5975 = v5972 ? v5974 : v5961;
                        v5978 = (exp2((log2(v5928) * 0.5f)));
                        v5979 = v5969;
                        v5980 = v5968;
                        v5981 = v5942;
                        v5982 = v5944;
                        v5983 = v5945;
                        v5984 = v5975;
                    }
                    bool v5985 = v5659 != 0u;
                    float v5987 = v5634 * (v5985 ? v5572 : v5579);
                    float v5988 = v5987 * v5984;
                    uint v5991 = asuint((mad(v5987, v5984, asfloat(v5660))));
                    uint v5994 = asuint((mad(v5988, v5980, asfloat(v5666))));
                    uint v5997 = asuint((mad(v5988, v5979, asfloat(v5665))));
                    uint v6000 = asuint((mad(v5988, v5978, asfloat(v5664))));
                    uint v6003 = asuint((mad(v5988, v5983, asfloat(v5663))));
                    uint v6006 = asuint((mad(v5988, v5982, asfloat(v5662))));
                    uint v6009 = asuint((mad(v5988, v5981, asfloat(v5661))));
                    v6012 = v5991;
                    v6013 = v6009;
                    v6014 = v6006;
                    v6015 = v6003;
                    v6016 = v6000;
                    v6017 = v5997;
                    v6018 = v5994;
                }
            }
            else
            {
                v6012 = v5660;
                v6013 = v5661;
                v6014 = v5662;
                v6015 = v5663;
                v6016 = v5664;
                v6017 = v5665;
                v6018 = v5666;
            }
            uint v6019 = v5659 + 1u;
            if (v6019 == 2u)
            {
                break;
            }
            else
            {
                v5659 = v6019;
                v5660 = v6012;
                v5661 = v6013;
                v5662 = v6014;
                v5663 = v6015;
                v5664 = v6016;
                v5665 = v6017;
                v5666 = v6018;
                continue;
            }
        }
        v6024 = v6012;
        v6025 = v6013;
        v6026 = v6014;
        v6027 = v6015;
        v6028 = v6016;
        v6029 = v6017;
        v6030 = v6018;
    }
    uint v6031 = QuadReadAcrossX(v6030);
    uint v6032 = QuadReadAcrossX(v6029);
    uint v6033 = QuadReadAcrossX(v6028);
    uint v6034 = QuadReadAcrossX(v6027);
    uint v6035 = QuadReadAcrossX(v6025);
    uint v6036 = QuadReadAcrossX(v6024);
    float v6039 = asfloat(v6032) + asfloat(v6029);
    uint v6040 = asuint(v6039);
    uint v6041 = QuadReadAcrossX(v6026);
    float v6044 = asfloat(v6031) + asfloat(v6030);
    uint v6045 = asuint(v6044);
    float v6048 = asfloat(v6035) + asfloat(v6025);
    uint v6049 = asuint(v6048);
    float v6052 = asfloat(v6033) + asfloat(v6028);
    uint v6053 = asuint(v6052);
    float v6056 = asfloat(v6036) + asfloat(v6024);
    uint v6057 = asuint(v6056);
    float v6060 = asfloat(v6041) + asfloat(v6026);
    uint v6061 = asuint(v6060);
    uint v6062 = QuadReadAcrossY(v6045);
    float v6065 = asfloat(v6034) + asfloat(v6027);
    uint v6066 = asuint(v6065);
    uint v6067 = QuadReadAcrossY(v6040);
    uint v6068 = QuadReadAcrossY(v6053);
    uint v6069 = QuadReadAcrossY(v6057);
    float v6071 = asfloat(v6062) + v6044;
    uint v6072 = QuadReadAcrossY(v6049);
    float v6074 = asfloat(v6067) + v6039;
    uint v6075 = QuadReadAcrossY(v6066);
    uint v6076 = QuadReadAcrossY(v6061);
    float v6078 = asfloat(v6068) + v6052;
    float v6080 = asfloat(v6069) + v6056;
    float v6082 = asfloat(v6075) + v6065;
    float v6084 = asfloat(v6076) + v6060;
    float v6086 = asfloat(v6072) + v6048;
    bool v6087 = 0.0f < v6080;
    float v6088 = 1.0f / v6080;
    float v6089 = v6088 * v6071;
    bool v6090 = v6071 == 0.0f;
    float v6091 = v6090 ? 0.0f : v6089;
    float v6092 = v6087 ? v6091 : v6071;
    float v6093 = v6088 * v6074;
    bool v6094 = v6074 == 0.0f;
    float v6095 = v6094 ? 0.0f : v6093;
    float v6096 = v6087 ? v6095 : v6074;
    float v6097 = v6088 * v6078;
    bool v6098 = v6078 == 0.0f;
    float v6099 = v6098 ? 0.0f : v6097;
    float v6100 = v6087 ? v6099 : v6078;
    float v6101 = v6088 * v6082;
    bool v6102 = v6082 == 0.0f;
    float v6103 = v6102 ? 0.0f : v6101;
    float v6104 = v6087 ? v6103 : v6082;
    float v6105 = v6088 * v6084;
    bool v6106 = v6084 == 0.0f;
    float v6107 = v6106 ? 0.0f : v6105;
    float v6108 = v6087 ? v6107 : v6084;
    float v6109 = v6088 * v6086;
    bool v6110 = v6086 == 0.0f;
    float v6111 = v6110 ? 0.0f : v6109;
    float v6112 = v6087 ? v6111 : v6086;
    float v6114 = v6092 * v6092;
    float v6115 = v6096 * v6096;
    float v6116 = v6100 * v6100;
    float v6117 = asfloat(0x419ffffeu) * (asfloat(0xbf733333u) + v5582);
    float v6118 = saturate(v6117);
    bool v6119 = !(0.0f < v6118);
    bool v6120 = v5554 != 0u;
    bool v6121 = v6119 || v5563;
    float4 probeParams = asfloat(t2_2.Load4(1996u + v5415));
    if (v6120 || v6121)
    {
        v6233 = v6116;
        v6234 = v6115;
        v6235 = v6114;
        v6236 = v6108;
        v6237 = v6104;
        v6238 = v6112;
        v6239 = v6048;
    }
    else
    {
        float v6124 = asfloat(0x3f82fc67u) * v609;
        float v6125 = asfloat(0x3f82fc67u) * v608;
        float v6126 = asfloat(0x3f82fc67u) * v610;
        float v6127 = v609 * v609;
        float v6128 = asfloat(0x3f5bab79u) * v608;
        float v6131 = asfloat(t1_129.Load((8u + (v24 & 12u))));
        float v6132 = v6131;
        float3 v6134 = probeParams.xyz;
        float v6137 = v6134.z;
        float v6138 = mad(v6137, v862, v6134.x);
        float v6139 = mad(v6137, v854, v6134.y);
        float4 v6140 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 0.0f), 0.0f);
        float v6141 = v6140.x;
        float v6142 = v6140.y;
        float v6143 = v6140.z;
        float v6144 = v6140.w;
        float4 v6145 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 1.0f), 0.0f);
        float v6146 = v6145.x;
        float v6147 = v6145.y;
        float v6148 = v6145.z;
        float v6149 = v6145.w;
        float4 v6150 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 2.0f), 0.0f);
        float v6151 = v6150.x;
        float v6152 = v6150.y;
        float v6153 = v6150.z;
        float v6154 = v6150.w;
        float4 v6155 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 3.0f), 0.0f);
        float v6156 = v6155.x;
        float v6157 = v6155.y;
        float v6158 = v6155.z;
        float v6159 = v6155.w;
        float4 v6160 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 4.0f), 0.0f);
        float v6161 = v6160.x;
        float v6162 = v6160.y;
        float v6163 = v6160.z;
        float v6164 = v6160.w;
        float4 v6165 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 5.0f), 0.0f);
        float v6166 = v6165.x;
        float v6167 = v6165.y;
        float v6168 = v6165.z;
        float v6169 = v6165.w;
        float4 v6170 = t2_14.SampleLevel(smp0, float3(v6138, v6139, 6.0f), 0.0f);
        float v6171 = v6170.x;
        float v6172 = v6170.y;
        float v6173 = v6170.z;
        float v6174 = asfloat(0x3f62dfcfu) * v6143;
        float v6175 = asfloat(0x3f62dfcfu) * v6142;
        float v6176 = asfloat(0x3f62dfcfu) * v6141;
        float v6180 = mad(v6153, v6126, mad(v6148, v6124, v6174));
        float v6181 = mad(v6149, v6125, mad(v6147, v6124, v6175));
        float v6182 = mad(v6146, v6124, mad(v6144, v6125, v6176));
        float v6185 = v6128 * v610;
        float v6188 = mad(v6151, v6126, v6182);
        float v6190 = asfloat(0x3edbab79u) * (mad(v608, v608, (-v6127)));
        float v6191 = mad(v6158, v6185, mad(v6154, v6125, v6180));
        float v6192 = mad(v6157, v6185, mad(v6152, v6126, v6181));
        float v6194 = (asfloat(0x3f5bab79u) * v609) * v610;
        float v6195 = v6128 * v609;
        float v6196 = v610 * v610;
        float v6197 = mad(v6159, v6190, mad(v6156, v6185, v6188));
        float v6198 = mad(v6162, v6194, v6192);
        float v6199 = mad(v6163, v6194, v6191);
        float v6201 = mad(v6175, v6132, (-v6108));
        float v6203 = mad(v6176, v6132, (-v6104));
        float v6204 = mad(v6161, v6194, v6197);
        float v6205 = mad(v6164, v6190, v6198);
        float v6206 = mad(v6168, v6195, v6199);
        float v6207 = mad(v6196, asfloat(0x3f3e3d6fu), asfloat(0xbe7da73eu));
        float v6209 = mad(v6174, v6132, (-v6112));
        float v6210 = mad(v6166, v6195, v6204);
        float v6211 = mad(v6167, v6195, v6205);
        float v6212 = mad(v6169, v6190, v6206);
        float v6213 = mad(v6201, v6118, v6108);
        float v6214 = mad(v6209, v6118, v6112);
        float v6218 = mad(v6203, v6118, v6104);
        float v6222 = max(0.0f, (v6132 * mad(v6171, v6207, v6210)));
        float v6223 = max(0.0f, (v6132 * mad(v6172, v6207, v6211)));
        float v6224 = max(0.0f, (v6132 * mad(v6173, v6207, v6212)));
        v6233 = (mad((v6224 - v6116), v6118, v6116));
        v6234 = (mad((v6223 - v6115), v6118, v6115));
        v6235 = (mad((v6222 - v6114), v6118, v6114));
        v6236 = v6213;
        v6237 = v6218;
        v6238 = v6214;
        v6239 = v6201;
    }
    bool v6240 = 0xffffffffu == v839;
    if (v6240)
    {
        v6247 = 1.0f;
    }
    else
    {
        v6247 = probeParams.w;
    }
    uint v6248 = v6240 ? 1u : 0u;
    uint v6249 = QuadReadAcrossX(v6248);
    uint v6250 = v6249 & v6248;
    uint v6251 = QuadReadAcrossY(v6250);
    if (0u != (v6250 & v6251))
    {
        v6914 = v608;
        v6915 = v609;
        v6916 = asuint(v854);
        v6917 = v886;
        v6918 = v6250;
        v6919 = v6251;
        v6920 = v6239;
    }
    else
    {
        float v6255 = -v885;
        bool v6261 = asfloat(0x3f7d70a4u) > (asfloat((2147483647u & asuint(v610))));
        float4 v6264 = t2_20.Load(int4((63u & uint(int(v13))), (63u & uint(int(v11))), 0u, 0u));
        float v6265 = v6264.x;
        float v6266 = v6261 ? 0.0f : 1.0f;
        float v6268 = v6266 * v609;
        float v6269 = v6261 ? 1.0f : 0.0f;
        float v6270 = v609 * v6269;
        float v6272 = mad(v6269, v608, (-(v6266 * v610)));
        float v6275 = mad(v6268, v6268, (mad(v6272, v6272, (v6270 * v6270))));
        float v6277 = rsqrt((max(v6275, asfloat(0x00800000u))));
        float v6278 = v6272 * v6277;
        float v6279 = v6268 * v6277;
        float v6281 = v6277 * (-v6270);
        float v6284 = v6255 * v6281;
        float v6286 = mad(v6279, v609, (-(v6278 * v610)));
        float v6289 = mad(v6281, v610, (-(v6279 * v608)));
        float v6290 = -v884;
        float v6294 = mad(v6278, v608, (-(v6281 * v609)));
        float v6295 = -v886;
        float v6296 = mad(v6279, v6295, mad(v6278, v6290, v6284));
        float v6298 = mad(v6294, v6295, mad(v6289, v6290, (v6255 * v6286)));
        float v6300 = v6298 * v1393;
        float v6302 = v6296 * v1393;
        float v6303 = mad(v897, v897, (mad(v6296, v6296, (v6298 * v6298))));
        float v6304 = rsqrt(v6303);
        float v6305 = v6300 * v6304;
        bool v6306 = v6300 == 0.0f;
        float v6307 = v6306 ? 0.0f : v6305;
        float v6308 = v6302 * v6304;
        bool v6309 = v6302 == 0.0f;
        float v6310 = v6309 ? 0.0f : v6308;
        float v6311 = v6304 * v897;
        bool v6312 = v897 == 0.0f;
        float v6313 = v6312 ? 0.0f : v6311;
        float v6314 = float(v1520);
        float v6317 = mad(v6313, v6313, (mad(v6310, v6310, (v6307 * v6307))));
        float v6319 = rsqrt((max(v6317, asfloat(0x00800000u))));
        float v6320 = frac(v6265);
        bool v6321 = v6320 >= 1.0f;
        float v6323 = mad(16.0f, (v6321 ? asfloat(0x3f7fffffu) : v6320), v6314);
        float v6324 = v6310 * v6319;
        uint v6326 = 15u & uint(v6323);
        float v6327 = v6307 * v6319;
        float v6332 = mad(v6324, v6324, (v6327 * v6327));
        float v6333 = float(reversebits(v6326));
        float v6334 = 0.0625f * (0.5f + float(v6326));
        float v6335 = v6319 * v6313;
        bool v6336 = 0.0f < v6332;
        float v6337 = rsqrt(v6332);
        float v6339 = v6327 * (-v6337);
        bool v6340 = v6327 == 0.0f;
        float v6341 = v6340 ? 0.0f : v6339;
        float v6342 = v6336 ? v6341 : 1.0f;
        float v6343 = v6337 * v6324;
        bool v6344 = v6324 == 0.0f;
        float v6345 = v6344 ? 0.0f : v6343;
        float v6346 = v6336 ? v6345 : 0.0f;
        float v6348 = sqrt(v6334);
        float v6349 = 1.0f + v6335;
        float v6351 = 0.5f * v6349;
        float v6352 = mad(v6349, -0.5f, 1.0f);
        float v6353 = -(trunc((asfloat(0x2f800000u) * v6333)));
        float v6354 = mad(asfloat(0x2f800000u), v6333, v6353);
        float v6357 = (v6354 - round(v6354)) * asfloat(0x40c90fdbu);
        float v6360 = cos(v6357) * v6348;
        float v6363 = mad((-v6360), v6360, 1.0f);
        float v6367 = mad(sqrt(v6363), v6352, ((v6348 * v6351) * sin(v6357)));
        float v6372 = max(0.0f, (mad((-v6367), v6367, v6363)));
        float v6377 = sqrt(v6372);
        float v6384 = mad(v6377, v6324, (mad(v6360, v6342, (-((v6346 * v6335) * v6367))))) * v1393;
        float v6386 = mad(v6377, v6327, (mad((v6342 * v6335), v6367, (v6360 * v6346)))) * v1393;
        float v6389 = max(0.0f, (mad(v6367, (mad(v6346, v6324, (-(v6342 * v6327)))), (v6377 * v6335))));
        float v6394 = mad(v6389, v609, (mad(v6386, v6289, (v6384 * v6278))));
        float v6395 = mad(v6389, v608, (mad(v6386, v6286, (v6384 * v6281))));
        float v6396 = mad(v6389, v610, (mad(v6386, v6294, (v6384 * v6279))));
        float v6399 = mad(v6396, v6396, (mad(v6395, v6395, (v6394 * v6394))));
        float v6401 = rsqrt((max(v6399, asfloat(0x00800000u))));
        float v6402 = v6401 * v6394;
        float v6403 = v6401 * v6395;
        float v6404 = v6401 * v6396;
        float v6407 = mad(v886, v6404, (mad(v885, v6403, (v884 * v6402))));
        float v6408 = mad(v6407, -2.0f, -0.0f);
        float v6409 = mad(v6408, v6402, v884);
        float v6410 = mad(v6408, v6403, v885);
        float v6411 = mad(v6408, v6404, v886);
        float v6414 = mad(v6411, v6411, (mad(v6410, v6410, (v6409 * v6409))));
        float v6416 = rsqrt((max(v6414, asfloat(0x00800000u))));
        float v6417 = v6410 * v6416;
        uint v6418 = asuint(v6417);
        float v6419 = v6409 * v6416;
        float v6420 = v6411 * v6416;
        float v6421 = abs(v6417);
        float v6422 = abs(v6419);
        float v6424 = min(v6421, v6422);
        bool v6425 = v6421 < v6422;
        uint v6426 = 2147483648u & v6418;
        float v6427 = asfloat(0x1f800000u) + max(v6421, v6422);
        float v6429 = v6424 * (1.0f / v6427);
        bool v6430 = v6424 == 0.0f;
        float v6431 = v6430 ? 0.0f : v6429;
        float v6432 = mad(v6431, asfloat(0xbccdf082u), asfloat(0x3d2ba368u));
        float v6433 = mad(v6432, v6431, asfloat(0x3db4962eu));
        float v6434 = mad(v6433, v6431, asfloat(0xbe7d450eu));
        float v6435 = mad(v6434, v6431, asfloat(0x3bc9c25au));
        float v6438 = mad(v6435, v6431, asfloat(0x3f22dfbeu));
        float v6439 = sqrt((1.0f - abs(v6420)));
        float v6440 = mad(v6438, v6431, asfloat(0x36887c4bu));
        float v6442 = mad((-v6438), v6431, asfloat(0x3f7fffbcu));
        bool v6443 = 0.0f > v6420;
        float v6444 = v6425 ? v6442 : v6440;
        float v6445 = -v6444;
        float v6446 = mad(v6439, v6445, v6439);
        uint v6447 = asuint(v6446);
        uint v6449 = asuint(mad(v6445, v6439, 1.0f));
        float v6450 = v6444 * v6439;
        float v6453 = asfloat(((v6443 ? v6449 : v6447) ^ v6426));
        float v6454 = mad(v6453, 0.5f, 0.5f);
        v6456 = 0u;
        v6457 = 0u;
        v6458 = v5459;
        v6459 = v5469;
        v6460 = v5465;
        [loop] while (true)
        {
            v6461 = asfloat(v6459);
            bool v6463 = abs(v6461) <= 1.0f;
            v6464 = asfloat(v6460);
            bool v6466 = abs(v6464) <= 1.0f;
            v6467 = asfloat(v6458);
            bool v6469 = abs(v6467) <= 1.0f;
            bool v6470 = v5580 <= v6457;
            bool v6471 = v6466 && v6463;
            bool v6472 = v6469 && v6471;
            if (v6470 || v6472)
            {
                break;
            }
            else
            {
                uint v6475 = v6457 + 1u;
                uint v6476 = v6475 << 4u;
                uint v6479 = 0x7fffffc0u - v5415;
                float4 v6482 = asfloat(t2_2.Load4(((min((v6476 + 1200u), v6479)) + v5415)));
                float v6486 = v6482.w;
                float v6489 = asfloat(t2_2.Load((min((v6476 + 1292u), v6479) + v5415)));
                uint v6492 = asuint(mad(v6486, v862, v6482.x));
                uint v6494 = asuint(mad(v6486, v854, v6482.y));
                uint v6496 = asuint(mad(v6489, v698, v6482.z));
                uint v6497 = v6456 + 1u;
                if (v6497 < 128u)
                {
                    v6456 = v6497;
                    v6457 = v6475;
                    v6458 = v6496;
                    v6459 = v6492;
                    v6460 = v6494;
                    continue;
                }
                else
                {
                    discard;
                    return output;
                }
            }
        }
        float v6500 = float(v5425);
        float v6501 = float(v5424);
        uint v6502 = asuint(v6419);
        uint v6503 = asuint(v6450);
        uint v6505 = 2147483647u & v6460;
        uint v6508 = asuint((1.0f - v6446));
        uint v6511 = (v6443 ? v6508 : v6503) ^ (2147483648u & v6502);
        float v6517 = max((max(asfloat((2147483647u & v6459)), asfloat(v6505))), asfloat((2147483647u & v6458)));
        float v6519 = mad(asfloat(v6511), 0.5f, 0.5f);
        float v6520 = mad(v6501, mad(v6461, 0.5f, 0.5f), -0.5f);
        bool v6521 = 1.0f > v6517;
        float v6522 = frac(v6520);
        bool v6523 = v6522 >= 1.0f;
        float v6524 = v6523 ? asfloat(0x3f7fffffu) : v6522;
        float v6526 = mad(v6501, mad(v6464, 0.5f, 0.5f), -0.5f);
        float v6527 = frac(v6526);
        bool v6528 = v6527 >= 1.0f;
        float v6529 = v6528 ? asfloat(0x3f7fffffu) : v6527;
        float v6531 = mad(v6500, mad(v6467, 0.5f, 0.5f), -0.5f);
        float v6532 = frac(v6531);
        bool v6533 = v6532 >= 1.0f;
        float v6534 = v6533 ? asfloat(0x3f7fffffu) : v6532;
        float v6536 = 1.0f - v6534;
        uint v6537 = uint(float(v6457));
        bool v6538 = v5580 != v6537;
        if (v6538 || v6521)
        {
            float v6542 = floor(v6520);
            float v6543 = 1.0f - v6524;
            float v6544 = floor(v6526);
            float v6545 = 1.0f - v6529;
            float v6546 = floor(v6531);
            uint v6547 = WaveGetLaneIndex();
            uint v6548 = uint(int(v6542));
            uint v6549 = uint(int(v6544));
            uint v6550 = v6537 << 4u;
            bool v6551 = v5554 != 8191u;
            uint v6552 = v1520 + v6547;
            float v6554 = (-v698) - v5547;
            float v6556 = (-v854) - v5540;
            float v6558 = (-v862) - v5578;
            uint v6559 = uint(int(v6546));
            uint v6560 = 1u & v6552;
            uint v6561 = (v6552 >> 1u) & 0x1u;
            uint v6562 = v6560 + v6548;
            uint v6563 = v6561 + v6549;
            bool v6564 = 1u == v6560;
            float v6565 = float(v6562);
            bool v6566 = 1u == v6561;
            float v6567 = float(v6563);
            uint v6568 = 1040u + v6550;
            float v6569 = 1.0f - v872;
            uint v6570 = v6563 | v6562;
            float v6572 = v6564 ? v6524 : v6543;
            float v6573 = (v6566 ? v6529 : v6545) * v6572;
            float v6574 = 0.5f + v6567;
            float v6575 = 0.5f + v6565;
            bool v6576 = v5554 == 8190u;
            uint v6580 = v5425 * v6563;
            uint v6582 = (v5425 * v6562) * v5424;
            uint v6583 = ((v5424 * v6537) * v5424) * v5425;
            float v6586 = mad((v6574 * v5463), 2.0f, -1.0f);
            float v6587 = mad((v6575 * v5463), 2.0f, -1.0f);
            uint v6589 = 8u + (v24 & 12u);
            uint v6590 = 0x7fffffc0u - v5415;
            uint v6592 = min(v6568, v6590) + v5415;
            uint v6595 = (min((v6550 + 1132u), v6590)) + v5415;
            uint v6596 = 1384u + v5415;
            uint v6597 = 1360u + v5415;
            v6600 = 0u;
            v6601 = 0u;
            v6602 = 0u;
            v6603 = 0u;
            v6604 = 0u;
            [loop] while (true)
            {
                uint v6605 = v6600 + v6559;
                bool v6607 = int(0xffffffffu) < int((v6570 | v6605));
                if (v6607)
                {
                    uint3 probeLayout = t2_2.Load3(v5415 + 1416u);
                    uint2 v6610 = probeLayout.yz;
                    uint v6611 = v6610.x;
                    bool v6613 = int(v6611) <= int(v6562);
                    bool v6614 = int(v6611) <= int(v6563);
                    bool v6615 = int(v6610.y) <= int(v6605);
                    bool v6616 = v6614 || v6613;
                    if (v6615 || v6616)
                    {
                        v6842 = v6601;
                        v6843 = v6602;
                        v6844 = v6603;
                        v6845 = v6604;
                    }
                    else
                    {
                        uint v6622 = min((((v6580 + v6605) + v6582) + v6583), 134217727u);
                        float4 v6623 = t2_15.Load(v6622);
                        uint v6625 = asuint(v6623.x);
                        bool v6626 = 0xffffffffu == v6625;
                        bool v6628 = 1u == ((v6625 >> 29u) & 0x1u);
                        if (v6628 || v6626)
                        {
                            v6820 = 0.0f;
                            v6821 = 0.0f;
                            v6822 = 0.0f;
                            v6823 = 0.0f;
                        }
                        else
                        {
                            uint v6634 = (131071u & v6625) >> 7u;
                            uint v6635 = 4u & (v6625 >> 29u);
                            float v6637 = (0.5f + float(v6605)) * v5453;
                            float v6638 = asfloat(t1_129.Load(v6589));
                            float v6639 = v6638;
                            float4 v6640 = asfloat(t2_2.Load4(v6592));
                            float v6644 = v6640.w;
                            float v6645 = asfloat(t2_2.Load(v6595));
                            float v6647 = mad(v6637, 2.0f, -1.0f);
                            uint v6648 = t2_2.Load(v6596);
                            uint v6649 = v6648;
                            float2 v6650 = asfloat(t2_2.Load2(v6597));
                            float v6651 = v6650.x;
                            float v6652 = v6650.y;
                            uint v6654 = probeLayout.x;
                            uint v6655 = v6654 + 2u;
                            float v6658 = float((1u + (v6655 * v6634)));
                            float v6659 = mad(v6644, v6586, v6640.y);
                            float v6660 = mad(v6644, v6587, v6640.x);
                            float v6661 = mad(v6645, v6647, v6640.z);
                            float v6662 = v6556 + v6659;
                            float v6663 = v6558 + v6660;
                            float v6664 = v6554 + v6661;
                            float v6665 = v6659 - v854;
                            float v6666 = v6660 - v862;
                            float v6668 = v6661 - v698;
                            float v6672 = mad(v6664, v6664, (mad(v6663, v6663, (v6662 * v6662))));
                            float v6673 = mad(v6668, v6668, (mad(v6666, v6666, (v6665 * v6665))));
                            float v6674 = rsqrt(v6672);
                            float v6675 = sqrt(v6672);
                            float v6676 = -v6674;
                            float v6677 = v6662 * v6676;
                            bool v6678 = v6662 == 0.0f;
                            float v6679 = v6678 ? 0.0f : v6677;
                            uint v6680 = asuint(v6679);
                            float v6681 = v6663 * v6676;
                            bool v6682 = v6663 == 0.0f;
                            float v6683 = v6682 ? 0.0f : v6681;
                            uint v6684 = asuint(v6683);
                            float v6685 = v6664 * v6674;
                            bool v6686 = v6664 == 0.0f;
                            float v6687 = v6686 ? 0.0f : v6685;
                            float v6689 = rsqrt((max(v6673, asfloat(0x00800000u))));
                            float v6690 = abs(v6683);
                            float v6691 = abs(v6679);
                            float v6692 = max(v6690, v6691);
                            float v6693 = min(v6690, v6691);
                            bool v6694 = v6690 < v6691;
                            uint v6695 = 2147483648u & v6680;
                            uint v6696 = 2147483648u & v6684;
                            float v6702 = mad((v6689 * v6666), v608, ((v6689 * v6665) * v609));
                            float v6703 = v6693 * (1.0f / (asfloat(0x1f800000u) + v6692));
                            bool v6704 = v6693 == 0.0f;
                            float v6705 = v6704 ? 0.0f : v6703;
                            float v6706 = mad(v6705, asfloat(0xbccdf082u), asfloat(0x3d2ba368u));
                            float v6707 = mad(v6706, v6705, asfloat(0x3db4962eu));
                            float v6708 = mad(v6707, v6705, asfloat(0xbe7d450eu));
                            float v6709 = mad(v6708, v6705, asfloat(0x3bc9c25au));
                            float v6712 = mad(v6709, v6705, asfloat(0x3f22dfbeu));
                            float v6713 = sqrt((1.0f - abs(v6687)));
                            float v6715 = mad((-v6712), v6705, asfloat(0x3f7fffbcu));
                            float v6716 = mad(v6712, v6705, asfloat(0x36887c4bu));
                            uint v6717 = 127u & v6625;
                            bool v6718 = -0.0f < v6687;
                            uint v6719 = (v6625 >> 17u) & 0xfffu;
                            float v6720 = v6694 ? v6715 : v6716;
                            float v6721 = -v6720;
                            float v6722 = mad(v6713, v6721, v6713);
                            uint v6723 = asuint(v6722);
                            uint v6725 = asuint((v6720 * v6713));
                            uint v6727 = asuint(mad(v6721, v6713, 1.0f));
                            uint v6730 = asuint((1.0f - v6722));
                            float v6735 = float(v6654);
                            float v6737 = float((1u + (v6655 * v6717)));
                            float v6738 = asfloat(((v6718 ? v6727 : v6723) ^ v6696));
                            float v6739 = mad(v6738, 0.5f, 0.5f);
                            float v6742 = mad(asfloat(((v6718 ? v6730 : v6725) ^ v6695)), 0.5f, 0.5f);
                            float v6745 = v6652 * mad(v6735, v6519, v6658);
                            float v6747 = v6651 * mad(v6735, v6454, v6737);
                            float v6749 = v6652 * mad(v6742, v6735, v6658);
                            float4 v6750 = t2_13.GatherRed(v5388, float2((v6651 * mad(v6739, v6735, v6737)), v6749));
                            uint v6756 = min((v6649 & 134217727u), 606782u);
                            Texture2D<float4> v6758 = ResourceDescriptorHeap[v6756];
                            float4 v6759 = v6758.SampleLevel(v841, float2(v6747, v6745), 0.0f);
                            float v6760 = v6759.x;
                            float v6761 = v6759.y;
                            float v6762 = v6759.z;
                            bool v6767 = max(0.0f, v6750.w) >= v6675;
                            bool v6768 = max(0.0f, v6750.z) >= v6675;
                            bool v6769 = max(0.0f, v6750.y) >= v6675;
                            bool v6770 = max(0.0f, v6750.x) >= v6675;
                            float v6772 = frac(mad(v6739, v6735, -0.5f));
                            bool v6773 = v6772 >= 1.0f;
                            float v6774 = v6773 ? asfloat(0x3f7fffffu) : v6772;
                            float v6775 = mad(v6742, v6735, -0.5f);
                            float v6777 = v6767 ? 1.0f : 0.0f;
                            bool v6779 = 0u == v6635;
                            float v6781 = v6770 ? 1.0f : 0.0f;
                            float v6782 = (v6769 ? 1.0f : 0.0f) - v6781;
                            float v6783 = mad(((v6768 ? 1.0f : 0.0f) - v6777), v6774, v6777);
                            float v6784 = frac(v6775);
                            bool v6785 = v6784 >= 1.0f;
                            uint v6789 = v6779 ? v6719 : 8189u;
                            float v6792 = v6639 * v6762;
                            float v6793 = mad((mad(v6774, v6782, v6781) - v6783), (v6785 ? asfloat(0x3f7fffffu) : v6784), v6783);
                            float v6794 = max(0.0f, (mad((v6689 * v6668), v610, v6702)));
                            float v6795 = v6639 * v6760;
                            float v6797 = v6639 * v6761;
                            float v6798 = max(0.0f, v6793) * v6794;
                            if (v6551)
                            {
                                bool v6807 = v5554 == v6789;
                                float v6809 = v6798 * (v6807 ? 1.0f : 0.0f);
                                v6812 = (v6576 ? v6798 : v6809);
                            }
                            else
                            {
                                bool v6800 = 0u != v6789;
                                bool v6801 = 8189u != v6789;
                                bool v6802 = v6801 && v6800;
                                float v6803 = v872 * v6798;
                                float v6804 = v6798 * v6569;
                                v6812 = (v6802 ? v6803 : v6804);
                            }
                            bool v6814 = asfloat(0x3e4ccccdu) > v6812;
                            float v6816 = (asfloat(0x41c7ffffu) * (v6812 * v6812)) * v6812;
                            v6820 = v6792;
                            v6821 = v6797;
                            v6822 = v6795;
                            v6823 = (v6814 ? v6816 : v6812);
                        }
                        bool v6824 = v6600 != 0u;
                        float v6826 = v6573 * (v6824 ? v6534 : v6536);
                        float v6827 = v6826 * v6823;
                        uint v6830 = asuint((mad(v6826, v6823, asfloat(v6601))));
                        uint v6833 = asuint((mad(v6827, v6822, asfloat(v6604))));
                        uint v6836 = asuint((mad(v6827, v6821, asfloat(v6603))));
                        uint v6839 = asuint((mad(v6827, v6820, asfloat(v6602))));
                        v6842 = v6830;
                        v6843 = v6839;
                        v6844 = v6836;
                        v6845 = v6833;
                    }
                }
                else
                {
                    v6842 = v6601;
                    v6843 = v6602;
                    v6844 = v6603;
                    v6845 = v6604;
                }
                uint v6846 = v6600 + 1u;
                if (v6846 == 2u)
                {
                    break;
                }
                else
                {
                    v6600 = v6846;
                    v6601 = v6842;
                    v6602 = v6843;
                    v6603 = v6844;
                    v6604 = v6845;
                    continue;
                }
            }
            v6850 = v6842;
            v6851 = v6843;
            v6852 = v6844;
            v6853 = v6845;
        }
        else
        {
            v6850 = 0u;
            v6851 = 0u;
            v6852 = 0u;
            v6853 = 0u;
        }
        uint v6854 = QuadReadAcrossX(v6853);
        uint v6855 = QuadReadAcrossX(v6850);
        uint v6856 = QuadReadAcrossX(v6852);
        uint v6857 = QuadReadAcrossX(v6851);
        float v6860 = asfloat(v6854) + asfloat(v6853);
        float v6864 = asfloat(v6855) + asfloat(v6850);
        float v6868 = asfloat(v6856) + asfloat(v6852);
        float v6872 = asfloat(v6857) + asfloat(v6851);
        uint v6874 = QuadReadAcrossY(asuint(v6860));
        uint v6875 = QuadReadAcrossY(asuint(v6864));
        uint v6876 = QuadReadAcrossY(asuint(v6868));
        uint v6877 = QuadReadAcrossY(asuint(v6872));
        float v6879 = asfloat(v6874) + v6860;
        float v6881 = asfloat(v6876) + v6868;
        float v6883 = asfloat(v6875) + v6864;
        float v6885 = asfloat(v6877) + v6872;
        bool v6886 = 0.0f < v6883;
        float v6887 = 1.0f / v6883;
        float v6888 = v6887 * v6879;
        bool v6889 = v6879 == 0.0f;
        float v6890 = v6889 ? 0.0f : v6888;
        float v6891 = v6886 ? v6890 : v6879;
        float v6892 = v6887 * v6881;
        bool v6893 = v6881 == 0.0f;
        float v6894 = v6893 ? 0.0f : v6892;
        float v6895 = v6886 ? v6894 : v6881;
        float v6896 = v6887 * v6885;
        bool v6897 = v6885 == 0.0f;
        float v6898 = v6897 ? 0.0f : v6896;
        float v6899 = v6886 ? v6898 : v6885;
        float v6901 = asfloat(t1_131.Load((8u + v5445)));
        float v6903 = mad(asfloat(0xbf666666u), v6901, 1.0f);
        uint v6904 = asuint(v6903);
        float v6905 = v6247 * v6903;
        float v6906 = v6905 * v6891;
        uint v6908 = asuint((v6905 * v6895));
        uint v6910 = asuint((v6905 * v6899));
        v6914 = v6891;
        v6915 = v6899;
        v6916 = v6904;
        v6917 = v6872;
        v6918 = v6910;
        v6919 = v6908;
        v6920 = v6906;
    }
    float2 exposure = asfloat(t1_129.Load2(v24 & 12u));
    if (v6240 && v679)
    {
        float2 v6931 = asfloat(t1_130.Load2((76u + ((v24 >> 2u) & 12u))));
        float v6936 = exposure.x;
        float4 v6939 = t2_29.SampleLevel(smp5, float2((v6931.x * v13), (v6931.y * v11)), 0.0f);
        float v6940 = v6939.x;
        float v6941 = v6939.y;
        float v6942 = v6939.z;
        uint v6943 = asuint(v6942);
        float v6944 = v6936 * v6940;
        uint v6946 = asuint((v6936 * v6941));
        v6950 = v6940;
        v6951 = v6941;
        v6952 = v6943;
        v6953 = (asuint((v6936 * v6942)));
        v6954 = v6946;
        v6955 = v6944;
    }
    else
    {
        v6950 = v6914;
        v6951 = v6915;
        v6952 = v839;
        v6953 = v6918;
        v6954 = v6919;
        v6955 = v6920;
    }
    float v6956 = asfloat(v6954);
    float v6959 = asfloat(0x3ea2f983u) * v5406;
    float v6962 = mad(asfloat(0x3e59999au), v6955, (asfloat(0x3f372474u) * v6956));
    float v6963 = v6959 * (1.0f - v5551);
    float v6964 = v6959 * (1.0f - v5480);
    float v6965 = v6959 * (1.0f - v5545);
    float v6966 = asfloat(v6953);
    float v6967 = mad(asfloat(0x3d93a92au), v6966, v6962);
    float v6968 = v6963 * v6235;
    float v6969 = v679 ? v6968 : v6951;
    float v6970 = v6964 * v6234;
    float v6971 = v6965 * v6233;
    float v6972 = v679 ? v6971 : v6950;
    float v6976 = mad((v6967 - v6955), v1864, v6955);
    float v6978 = mad((v6967 - v6966), v1864, v6966);
    float v6979 = (mad((v6967 - v6956), v1864, v6956)) * v5480;
    float v6980 = v679 ? v6979 : v6917;
    bool v6981 = v1815 && v679;
    if (v6981)
    {
        v7007 = (v679 ? 0u : v6952);
    }
    else
    {
        uint v6986 = (v24 >> 12u) & 12u;
        uint v6988 = min(((v1259 * 48u) | 12u), (0x7fffffc0u - v6986));
        uint v6990 = t2_8.Load((v6988 + v6986));
        uint v6997 = (((v6990 >> 16u) << 5u) | 4u) + ((v24 >> 14u) & 12u);
        uint v6998 = t2_7.Load(v6997);
        bool v7001 = ((v6998 >> 1u) & 0x1u) == 1u;
        uint v7002 = v7001 ? 0xffffffffu : 0u;
        v7007 = (v679 ? v7002 : v6952);
    }
    float v7008 = v6976 * v5551;
    float v7009 = v6978 * v5545;
    bool v7010 = 0xffffffffu == v7007;
    if (v7010 ? false : v679)
    {
        v7072 = v6972;
        v7073 = v6969;
        v7074 = v7009;
        v7075 = asuint(v6980);
        v7076 = v7008;
        v7077 = v6970;
    }
    else
    {
        float v7017 = log2((saturate((1.0f - v1389))));
        uint v7019 = (v24 >> 10u) & 12u;
        float4 v7021 = asfloat(t2_9.Load4((144u + v7019)));
        float v7023 = v7021.y;
        float v7025 = v7021.w;
        float3 v7027 = asfloat(t2_9.Load3((164u + v7019)));
        float v7028 = v7027.x;
        float v7031 = 1.0f / v7021.x;
        float v7032 = v7025 * v7017;
        bool v7033 = v7025 == 0.0f;
        float v7034 = v7033 ? 0.0f : v7032;
        float v7036 = asfloat(t2_9.Load((24u + v7019)));
        float3 v7038 = asfloat(t2_9.Load3(v7019));
        float v7039 = v7021.z - v7023;
        float v7047 = v170 * v7031;
        bool v7048 = v170 == 0.0f;
        float v7051 = mad(v7039, (saturate((v7048 ? 0.0f : v7047))), v7023);
        float v7054 = ((saturate((v7027.z + v610))) * v7051) * mad((v7027.y - v7028), exp2(v7034), v7028);
        float v7055 = v7036 * v7054;
        float v7056 = v7038.x * v7055;
        float v7057 = v7038.y * v7055;
        float v7058 = v7038.z * v7055;
        float v7059 = mad(v7056, v6968, v6968);
        float v7060 = v679 ? v7059 : v6951;
        float v7061 = mad(v7057, v6970, v6970);
        float v7062 = mad(v7058, v6971, v6971);
        float v7064 = mad(v7056, v7008, v7008);
        float v7065 = mad(v7057, v6979, v6979);
        v7072 = (v679 ? v7062 : v6950);
        v7073 = v7060;
        v7074 = mad(v7058, v7009, v7009);
        v7075 = (asuint((v679 ? v7065 : v6917)));
        v7076 = v7064;
        v7077 = v7061;
    }
    float v7084 = asfloat(0x3da2f983u) * v6237;
    float v7085 = asfloat(0x3da2f983u) * v6238;
    float v7086 = asfloat(0x3da2f983u) * v6236;
    float v7089 = (cb128[(13u + v4)]).z;
    float v7091 = v7073 + v5378;
    float v7093 = 1.0f / v1444;
    float v7094 = float(((v1520 + 9u) & 63u));
    float v7095 = asfloat(0xbfb8aa3bu) * v1286;
    float v7096 = asfloat(0xbfb8aa3bu) * v1274;
    float v7097 = v7077 + v5376;
    float v7098 = v7084 + v5379;
    float v7099 = v7086 + v5380;
    float v7100 = v7095 * v1879;
    float v7101 = asfloat(0xbfb8aa3bu) * v1289;
    float v7102 = v7096 * v1879;
    float v7103 = v170 * v7093;
    bool v7104 = v170 == 0.0f;
    float v7106 = saturate((v7104 ? 0.0f : v7103));
    float v7107 = 1.0f - v5389;
    float4 v7111 = asfloat(t1_130.Load4((68u + ((v24 >> 2u) & 12u))));
    float v7112 = v7111.x;
    float v7113 = v7111.y;
    float v7114 = v7111.z;
    float v7115 = v7111.w;
    float v7116 = v7101 * v1879;
    float2 v7118 = asfloat(t2_2.Load2((560u + v5415)));
    float v7119 = v7118.x;
    float v7120 = v7118.y;
    float2 v7122 = asfloat(t2_2.Load2((592u + v5415)));
    float v7123 = v7122.x;
    float v7125 = exp2(v7100);
    float v7127 = max(asfloat(0x358637bdu), v1286);
    float v7130 = v7072 + v5375;
    float v7131 = (1.0f - v7089) * v7107;
    float v7132 = mad(v7131, (v7099 - v7097), v7097);
    float v7133 = mad(v7131, (v7098 - v7091), v7091);
    float v7134 = exp2(v7102);
    float v7135 = v7114 * v13;
    float v7136 = v679 ? v7135 : v1286;
    float v7137 = v7115 * v11;
    float v7138 = v679 ? v7137 : v1879;
    float v7139 = v7085 + v5377;
    float v7140 = mad(v7106, v7122.y, 1.0f);
    float4 v7142 = asfloat(t2_2.Load4((1872u + v5415)));
    float v7143 = v7142.x;
    float v7144 = v7142.y;
    float v7145 = v7142.z;
    float v7146 = v7142.w;
    float v7147 = v7112 * v7135;
    float v7148 = v7113 * v7137;
    float v7149 = v7139 - v7130;
    float v7150 = log2(v7140);
    float v7151 = asfloat(0x3f372474u) * v7132;
    uint v7152 = uint(int(v7147));
    uint v7153 = uint(int(v7148));
    float4 v7154 = t2_39.SampleLevel(smp5, float2(v7136, v7138), 0.0f);
    float v7155 = v7154.x;
    float v7156 = max(asfloat(0x358637bdu), v1274);
    float v7157 = exp2(v7116);
    float v7158 = float(int(v7152));
    float v7159 = float(int(v7153));
    float v7160 = mad(v7131, v7149, v7130);
    float v7161 = v7123 * v7150;
    bool v7162 = v7123 == 0.0f;
    float v7163 = v7162 ? 0.0f : v7161;
    float v7164 = v679 ? v7163 : v610;
    float v7165 = max(asfloat(0x358637bdu), v1289);
    float v7166 = mad(asfloat(0x40b2d2d8u), v7094, v7158);
    float v7167 = mad(asfloat(0x40b2d2d8u), v7094, v7159);
    float v7168 = mad(asfloat(0x3e59999au), v7133, v7151);
    float v7169 = v7099 * v1255;
    float v7170 = v7076 + v5372;
    float v7171 = asfloat(0x3bbf4590u) * v7166;
    float v7172 = asfloat(0x3bbf4590u) * v7167;
    float v7173 = v7098 * v1266;
    float v7174 = 1.0f - v7134;
    float v7175 = 1.0f - v7125;
    float v7176 = mad(asfloat(0x3d897143u), v7167, v7171);
    float v7177 = mad(asfloat(0x3d897143u), v7166, v7172);
    float v7178 = 1.0f / v7127;
    float v7179 = v7074 + v5373;
    float v7180 = v7139 * v1281;
    float v7181 = frac(v7176);
    bool v7182 = v7181 >= 1.0f;
    float v7183 = v7182 ? asfloat(0x3f7fffffu) : v7181;
    float v7184 = frac(v7177);
    bool v7185 = v7184 >= 1.0f;
    float v7186 = v7185 ? asfloat(0x3f7fffffu) : v7184;
    float v7187 = 1.0f / v7156;
    float v7188 = v7173 * v7174;
    float v7189 = 1.0f - v7157;
    float v7190 = asfloat(0x4253ee82u) * v7183;
    float v7191 = asfloat(0x4253ee82u) * v7186;
    float v7192 = v7169 * v7175;
    float v7194 = mad((-v5545), v1878, 1.0f);
    float v7195 = mad(asfloat(0x3d93a92au), v7160, v7168);
    float v7196 = frac(v7190);
    bool v7197 = v7196 >= 1.0f;
    float v7198 = v7197 ? asfloat(0x3f7fffffu) : v7196;
    float v7199 = frac(v7191);
    bool v7200 = v7199 >= 1.0f;
    float v7201 = v7200 ? asfloat(0x3f7fffffu) : v7199;
    float v7202 = 1.0f / v7165;
    float v7204 = mad((-v5480), v1878, 1.0f);
    float v7206 = asfloat(v7075) + v5374;
    float v7207 = mad(v7198, 2.0f, -1.0f);
    float v7208 = mad(v7201, 2.0f, -1.0f);
    float v7209 = v7180 * v7189;
    float v7211 = saturate(mad(v170, v7143, v7144));
    float v7212 = v7188 * v7187;
    float v7213 = mad(v7120, v7207, v7137);
    float v7214 = v679 ? v7213 : v7072;
    float v7215 = mad(v7119, v7208, v7135);
    float v7216 = v679 ? v7215 : v7073;
    float v7217 = v7192 * v7178;
    float v7218 = mad(v7125, v7204, -1.0f);
    float v7219 = mad(v7157, v7194, -1.0f);
    float v7220 = v7195 - v7132;
    float4 v7221 = t2_26.SampleLevel(v5388, float3(v7216, v7214, v7164), 0.0f);
    float v7222 = v7221.x;
    float v7223 = v7221.y;
    float v7224 = v7221.z;
    float4 v7225 = t2_36.SampleLevel(v5388, float3(v7216, v7214, v7164), 0.0f);
    float v7226 = v7225.x;
    float v7227 = v7225.y;
    float v7228 = v7225.z;
    float v7229 = v679 ? v7226 : v610;
    float v7230 = v679 ? v7227 : v7072;
    float v7231 = v679 ? v7228 : v7073;
    float v7232 = v7107 * v1878;
    float v7233 = v7195 - v7133;
    float v7235 = mad((-v5551), v1878, 1.0f);
    float v7236 = v7209 * v7202;
    float v7237 = mad(v7220, v1864, v7132);
    float v7238 = mad(v7145, v7211, v7146);
    float v7239 = v7206 * v1878;
    float v7240 = v7232 * v7217;
    float v7241 = v7195 - v7160;
    float v7242 = mad(v7233, v1864, v7133);
    float v7243 = mad(v7134, v7235, -1.0f);
    float v7244 = v7170 * v1878;
    float v7245 = v7232 * v7212;
    float v7246 = v7232 * v7236;
    float v7247 = v7179 * v1878;
    float v7248 = v7237 * v5389;
    float v7249 = mad(v7239, v7238, v7240);
    float v7250 = mad(v7243, v1878, 1.0f);
    float v7251 = mad(v7241, v1864, v7160);
    float v7252 = mad(v7247, v7238, v7246);
    float v7253 = mad(v7218, v1878, 1.0f);
    float v7254 = mad(v7248, v1357, v7249);
    float v7255 = mad(v7219, v1878, 1.0f);
    float v7256 = v7242 * v5389;
    float v7257 = mad(v7244, v7238, v7245);
    float v7258 = mad(v7237, v5389, v7249);
    float v7259 = v7251 * v5389;
    float v7260 = mad(v7255, v7107, -1.0f);
    float v7261 = mad(v7253, v7107, -1.0f);
    float v7262 = mad(v7256, v1356, v7257);
    float v1447 = asfloat(t2_10.Load(v26));
    float v1448 = v1447;
    float v7263 = v1448 * v7258;
    float v7264 = mad(v7242, v5389, v7257);
    float v7265 = mad(v7259, v1358, v7252);
    float v7266 = mad(v7250, v7107, -1.0f);
    float v7267 = mad(v7251, v5389, v7252);
    float v7268 = asfloat(0x3f372474u) * v7263;
    float v7269 = v1448 * v7264;
    float v7270 = mad(v7261, v1448, 1.0f);
    float v7271 = v679 ? v7270 : v5545;
    float v7272 = v1448 * v7266;
    float v7273 = mad(v7266, v1448, 1.0f);
    float v7274 = v679 ? v7273 : v5389;
    float v7275 = v1448 * v7267;
    float v7276 = mad(asfloat(0x3e59999au), v7269, v7268);
    float v7277 = mad(v7260, v1448, 1.0f);
    float v7278 = v679 ? v7277 : v1356;
    float v7279 = v1448 * v7260;
    float v7280 = v1448 * v7262;
    float v7281 = v1448 * v7261;
    float v7282 = mad(asfloat(0x3d93a92au), v7275, v7276);
    float v7283 = v1448 * v7254;
    float v7284 = v1448 * v7265;
    float v7286 = max(max(v7273, v7270), v7277);
    float v7287 = v679 ? v7155 : v1389;
    bool v7288 = isfinite(v7155);
    if (v7288 && v679)
    {
        float4 v7297 = t2_35.SampleLevel(v841, float2(v7136, v7138), 0.0f);
        float v7298 = v7297.x;
        float v7299 = v7297.y;
        float v7300 = v7297.z;
        float v7303 = exposure.x;
        float4 v7304 = t2_28.SampleLevel(v841, float2(v7136, v7138), 0.0f);
        float v7305 = v7304.x;
        float v7306 = v7304.y;
        float v7307 = v7304.z;
        float v7310 = abs((v7287 - v170));
        float v7311 = v7310 * (1.0f / v170);
        bool v7312 = v7310 == 0.0f;
        float v7315 = saturate((10.0f * (v7312 ? 0.0f : v7311)));
        float v7316 = -v7303;
        float v7317 = mad(v7316, v7298, v7226);
        float v7318 = v7303 * v7298;
        float v7319 = mad(v7316, v7299, v7227);
        float v7320 = v7303 * v7299;
        float v7321 = mad(v7316, v7300, v7228);
        float v7322 = v7303 * v7300;
        float v7323 = mad(v7315, v7317, v7318);
        float v7324 = v7222 - v7305;
        float v7325 = mad(v7315, v7319, v7320);
        uint v7326 = asuint(v7325);
        float v7327 = v7224 - v7307;
        float v7328 = mad(v7315, v7321, v7322);
        uint v7329 = asuint(v7328);
        v7335 = mad(v7324, v7315, v7305);
        v7336 = (mad((v7223 - v7306), v7315, v7306));
        v7337 = mad(v7327, v7315, v7307);
        v7338 = v7323;
        v7339 = v7325;
        v7340 = v7328;
        v7341 = v7326;
        v7342 = v7329;
    }
    else
    {
        uint v7291 = asuint(v1389);
        v7335 = v7222;
        v7336 = v7223;
        v7337 = v7224;
        v7338 = v7229;
        v7339 = v7230;
        v7340 = v7231;
        v7341 = v7291;
        v7342 = v7075;
    }
    float4 v7344 = cb130[(184u + v4)];
    float v7345 = v7344.x;
    bool v7346 = v7345 <= 0.0f;
    if (v7346 ? v679 : v6981)
    {
        v7438 = v7335;
        v7439 = v7336;
        v7440 = v7337;
        v7441 = v7338;
        v7442 = v7339;
        v7443 = v7340;
        v7444 = v7007;
    }
    else
    {
        uint v7352 = (v24 >> 12u) & 12u;
        uint v7354 = min(((v1259 * 48u) | 12u), (0x7fffffc0u - v7352));
        uint v7356 = t2_8.Load((v7354 + v7352));
        uint v7363 = (((v7356 >> 16u) << 5u) | 4u) + ((v24 >> 14u) & 12u);
        uint v7364 = t2_7.Load(v7363);
        if ((v7364 & 32772u) != 4u)
        {
            v7438 = v7335;
            v7439 = v7336;
            v7440 = v7337;
            v7441 = v7338;
            v7442 = v7339;
            v7443 = v7340;
            v7444 = v7007;
        }
        else
        {
            uint v7371 = v7153 >> 4u;
            uint v7373 = 1u << (15u & v7153);
            uint2 v7377 = t1_128.Load2((900u + ((v24 & 3u) << 2u)));
            uint v7382 = min((v7377.x + 0xffffffffu), v7152);
            uint v7383 = v679 ? v7382 : v7341;
            uint v7384 = min((v7377.y + 0xffffffffu), v7371);
            uint v7385 = v679 ? v7384 : v7342;
            uint4 v7386 = t2_19.Load(int3(v7383, v7385, 0u));
            uint4 v7388 = t2_24.Load(int3(v7383, v7385, 0u));
            uint v7390 = v7388.x & v7373;
            uint v7392 = v7386.x & v7373;
            bool v7394 = 0u != (v679 ? v7390 : v6916);
            bool v7395 = 0u != (v679 ? v7392 : v7007);
            bool v7396 = !v679;
            bool v7397 = v7394 || v7396;
            bool v7399 = !(v7394 && v679);
            if (v7395 ? v7399 : v7397)
            {
                v7428 = v7335;
                v7429 = v7336;
                v7430 = v7337;
                v7431 = v7338;
                v7432 = v7339;
                v7433 = v7340;
                v7434 = v7007;
            }
            else
            {
                float v7403 = v7344.z;
                float v7408 = 1.0f - v7336;
                float v7409 = 1.0f - v7337;
                float v7411 = 1.0f / (max(asfloat(0x38d1b717u), (v7344.w - v7403)));
                float v7414 = mad((v7344.y + -1.0f), (saturate(((v170 - v7403) * v7411))), 1.0f);
                float v7415 = 1.0f - v7335;
                float v7417 = mad((-v7414), v7345, 1.0f);
                uint v7418 = asuint(v7417);
                float v7419 = v7345 * v7414;
                float v7420 = v7417 * v7338;
                float v7421 = v7417 * v7339;
                float v7422 = v7417 * v7340;
                v7428 = mad(v7419, v7415, v7335);
                v7429 = mad(v7419, v7408, v7336);
                v7430 = mad(v7419, v7409, v7337);
                v7431 = v7420;
                v7432 = v7421;
                v7433 = v7422;
                v7434 = v7418;
            }
            v7438 = v7428;
            v7439 = v7429;
            v7440 = v7430;
            v7441 = v7431;
            v7442 = v7432;
            v7443 = v7433;
            v7444 = v7434;
        }
    }

    // Apply the per-pixel coverage predicate to both render targets.
    float v7445 = v679 ? v7286 : v1289;
    float v7447 = 1.0f - v7286;
    float v7448 = asfloat(v7444);
    float v7450 = max(max(v7438, v7439), v7440);
    float v7452 = mad(asfloat(0x3e59999au), v7441, (asfloat(0x3f372474u) * v7442));
    float v7455 = mad(v7283, v7439, (-(v7442 * v7281)));
    float v7456 = mad(asfloat(0x3d93a92au), v7443, v7452);
    float v7459 = mad(v7280, v7438, (-(v7441 * v7272)));
    float v7462 = mad(v7284, v7440, (-(v7443 * v7279)));
    float v7466 = exposure.y;
    float v7468 = v7466 * mad(v7450, v7282, (v7456 * v7447));
    float v7469 = v679 ? v7468 : v7441;
    float v7470 = v7466 * v7462;
    float v7471 = v679 ? v7470 : v7442;
    float v7472 = v7466 * v7455;
    float v7473 = v679 ? v7472 : v7443;
    float v7474 = v7466 * v7459;
    float v7475 = v679 ? v7474 : v7448;
    if (!v679) discard;
    output.target0.x = v7475;
    output.target0.y = v7473;
    output.target0.z = v7471;
    output.target0.w = v7469;
    output.target1.x = v7274;
    output.target1.y = v7271;
    output.target1.z = v7278;
    output.target1.w = v7445;
    return output;
}
