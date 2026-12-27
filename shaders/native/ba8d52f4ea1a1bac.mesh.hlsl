// BINDS: adcd10b48cfdfa34
// Compile main with DXC -T ms_6_6 -HV 2021 -O3 -Gis -WX -Qstrip_reflect.
// Apply build_ada_lighting.restore_mad to the -dumpbin listing to keep
// explicit FMads fusible. Assemble and sign with native/tools/meshes/asm.cpp.
// Glass mesh. WaveSize is only valid on compute and node shaders.
// Numbered values refer to the form-0 listing.

cbuffer CB0 : register(b0, space0) { float4 cb0[5]; };
ByteAddressBuffer t1_252 : register(t252, space1);
ByteAddressBuffer t1_255 : register(t255, space1);
ByteAddressBuffer t1_3 : register(t3, space1);
ByteAddressBuffer t2_0 : register(t0, space2);

struct Varyings
{
    precise noperspective float4 position : SV_Position;
    float4 color0 : COLOR0;
    float4 color1 : COLOR1;
    float2 uv : TEXCOORD0;
    float4 t1 : TEXCOORD1;
    float4 t4 : TEXCOORD4;
    float4 t3 : TEXCOORD3;
    float3 t21 : TEXCOORD21;
    float3 t14 : TEXCOORD14;
};

#include "gbuffer_words.hlsli"

[numthreads(128, 1, 1)]
[outputtopology("triangle")]
void main(uint gi : SV_GroupIndex, uint3 gid : SV_GroupID,
          out vertices Varyings verts[128], out indices uint3 tris[128])
{
    float v206, v207, v208, v254, v255, v256, v257, v483, v484, v485;
    float v486, v487, v488;
    uint v118, v333, v334;

    uint v4 = asuint(cb0[4u]).y;
    uint4 v6 = asuint(cb0[(2u + v4)]);
    uint4 v12 = asuint(cb0[(3u + v4)]);
    uint v17 = (v6.x >> 5u) << 2u;
    Buf instances = buf(t1_252.Load(v17 + 336u));
    ByteAddressBuffer instanceData = ResourceDescriptorHeap[instances.slot];
    uint2 instance = read2(instanceData, instances.base, v12.z + 8u);
    uint v45 = (v6.y >> 5u) << 2u;
    Buf draw = buf(t1_252.Load(v45 + 8u));
    uint materialOffset = draw.L(20u) * 48u;
    Buf materials = buf(t1_252.Load(v17 + 356u));
    uint materialLimit = 0x7fffffc0u - materials.base;
    uint2 record = materials.L2(min(materialOffset, materialLimit));
    uint v86 = materials.L(min(materialOffset + 44u, materialLimit));
    uint v91 = (asuint(cb0[(4u + v4)])).z;
    uint v92 = v12.y;
    uint headerOffset = (v91 >> 28u) & 12u;
    uint2 groupHeader = t2_0.Load2(headerOffset);
    uint v96 = gid.x & 33554431u;
    if ((v92 & 268435456u) == 0u)
    {
        bool v115 = (groupHeader.x & 131071u) > v96;
        v118 = (v115 ? v96 : 0u);
    }
    else
    {
        uint v98 = v92 & 1023u;
        Buffer<float4> v103 = ResourceDescriptorHeap[v98];
        float4 v104 = v103.Load((((v92 >> 6u) & 2097136u) + v96));
        uint v107 = WaveReadLaneFirst(asuint(v104.x));
        v118 = (v107 & 65535u);
    }

    // Resolve the local vertex and primitive ranges from the meshlet header.
    uint v124 = groupHeader.y;
    uint2 v128 = t2_0.Load2((((v118 << 4u) | 12u) + headerOffset));
    uint v129 = v128.x;
    uint v130 = v128.y;
    uint vertexCount = (v129 & 127u) + 1u;
    bool hasVertex = vertexCount > gi;
    uint v136 = ((groupHeader.x << 4u) & 2097136u) | 12u;
    // Each packed primitive contains three 7-bit indices. Both counts
    // already fit in 128. Emit one triangle per primitive, zeroing all
    // three indices for an invalid reference just as in the source.
    uint count = ((v129 >> 7u) & 127u) + 1u;
    uint first = ((v129 << 1u) & 65536u) | (v130 >> 16u);
    SetMeshOutputCounts(vertexCount, count);
    if (gi < count)
    {
        uint address = ((first + gi) << 2u) + v136 + headerOffset;
        tris[gi] = triangleIndices(t2_0.Load(address), vertexCount);
    }

    if (hasVertex)
    {
        // Decode the vertex streams only for lanes with a vertex.
        uint v143 = ((v129 << 2u) & 65536u) | (v130 & 65535u);
        uint4 v146 = t1_3.Load4(0u);
        uint v147 = v146.x;
        uint v148 = v146.y;
        uint v149 = v146.z;
        uint v150 = v146.w;
        float4 v151 = asfloat(t1_3.Load4(96u));
        float v152 = v151.x;
        float v153 = v151.y;
        float v154 = v151.z;
        float v155 = v151.w;
        float4 v156 = asfloat(t1_3.Load4(112u));
        float v157 = v156.x;
        float v158 = v156.y;
        float v160 = v156.w;
        uint v166 = (gi << 1u) + (((v143 << 1u) + v136) + (v124 << 2u));
        uint v169 = min(((2147483644u & v166) + headerOffset), 0x7fffffc0u);
        uint v170 = t2_0.Load(v169);
        uint v171 = v170;
        uint v172 = 65535u & v171;
        uint v173 = v171 >> 16u;
        bool v175 = 1u == ((v166 >> 1u) & 0x1u);
        uint v176 = v175 ? v173 : v172;
        uint2 v182 = t1_3.Load2(streamAddress(v147, v176));
        uint v183 = v182.x;
        uint v184 = v182.y;
        uint v188 = (v183 & 255u) | ((v184 << 8u) & 16776960u);
        float v191 = mad((float((v184 >> 16u))), v156.z, v154);
        float v194 = mad((float((v183 >> 8u))), v157, v152);
        float v196 = mad(float(v188), v158, v153);
        uint v197 = asuint(v155);
        if (v197 == 0u)
        {
            v206 = v194;
            v207 = v196;
            v208 = v191;
        }
        else
        {
            bool v200 = v197 == 1u;
            v206 = (v200 ? v194 : v191);
            v207 = (v200 ? v191 : v196);
            v208 = (v200 ? v196 : v194);
        }
        uint v213 = streamAddress(v148, v176);
        if ((v148 & 15u) != 6u)
        {
            float4 v248 = asfloat(t1_3.Load4(v213));
            v254 = v248.x;
            v255 = v248.y;
            v256 = v248.z;
            v257 = v248.w;
        }
        else
        {
            uint packedColor = t1_3.Load(v213);
            v254 = unorm8(packedColor & 255u);
            v255 = unorm8((packedColor >> 8u) & 255u);
            v256 = unorm8((packedColor >> 16u) & 255u);
            v257 = unorm8(packedColor >> 24u);
        }
        uint layerHeader = t1_3.Load(48u);
        uint layerUV = t1_3.Load(streamAddress(layerHeader, v176));
        float v273 = unorm8(layerUV & 255u);
        float v280 = unorm8((layerUV >> 8u) & 255u);
        uint v285 = streamAddress(v150, v176);
        if ((v150 & 15u) != 2u)
        {
            uint packedUV = t1_3.Load(v285);
            v333 = asuint(v160 * snorm16(asint(packedUV << 16u) >> 16u));
            v334 = asuint(v160 * snorm16(asint(packedUV) >> 16u));
        }
        else
        {
            uint2 uv = t1_3.Load2(v285);
            v333 = uv.x;
            v334 = uv.y;
        }
        uint v340 = t1_3.Load(streamAddress(v149, v176));
        uint v341 = v340;
        if (0 > int(v341))
        {
            float v412 = mad(asfloat(0x3b002008u), (float(((v341 >> 10u) & 0x3ffu))), -1.0f);
            float v416 = mad(asfloat(0x3b002008u), (float((1023u & v341))), -1.0f);
            float v419 = (1.0f - abs(v416)) - abs(v412);
            uint v422 = asuint((saturate((-v419))));
            uint v423 = v422 ^ 2147483648u;
            bool v424 = 0.0f <= v412;
            float v427 = (asfloat((v424 ? v423 : v422))) + v412;
            bool v428 = 0.0f <= v416;
            float v431 = (asfloat((v428 ? v423 : v422))) + v416;
            bool v432 = v419 == 0.0f;
            float v435 = mad(v419, v419, (mad(v431, v431, (v427 * v427))));
            float v436 = rsqrt(v435);
            float v437 = v436 * v419;
            float v438 = v432 ? 0.0f : v437;
            bool v439 = v427 == 0.0f;
            float v440 = v427 * v436;
            float v441 = v439 ? 0.0f : v440;
            float v444 = mad((float(((v341 >> 20u) & 0x3ffu))), asfloat(0x3bc9422cu), asfloat(0xc0490fdbu));
            float v447 = -(trunc((asfloat(0x3e22f983u) * v444)));
            float v448 = mad(v444, asfloat(0x3e22f983u), v447);
            bool v449 = v431 == 0.0f;
            float v450 = v431 * v436;
            float v451 = v449 ? 0.0f : v450;
            float v453 = v448 - round(v448);
            bool v454 = 0.0f <= v438;
            float v455 = v454 ? 1.0f : -1.0f;
            bool v457 = v441 == 0.0f;
            float v458 = 1.0f / mad(v436, v419, v455);
            float v459 = v441 * v458;
            float v460 = v457 ? 0.0f : v459;
            bool v461 = v451 == 0.0f;
            float v462 = v458 * v451;
            float v463 = v461 ? 0.0f : v462;
            float v465 = mad(v460, v441, (-v455));
            float v466 = v460 * v451;
            float v467 = v453 * asfloat(0x40c90fdbu);
            float v468 = sin(v467);
            float v471 = v455 * v451;
            float v473 = cos(v467);
            float v474 = mad(mad(v463, v471, -1.0f), v473, (-(v466 * v468)));
            float v478 = mad((v455 * v466), v473, (-(v465 * v468)));
            v483 = (mad(v471, v473, (-(v441 * v468))));
            v484 = v478;
            v485 = v438;
            v486 = v474;
            v487 = v441;
            v488 = v451;
        }
        else
        {
            float v346 = mad(asfloat(0x3c008081u), (float(((v341 >> 8u) & 0xffu))), -1.0f);
            float v350 = mad(asfloat(0x3c008081u), (float((v341 & 255u))), -1.0f);
            float v353 = (1.0f - abs(v350)) - abs(v346);
            float v356 = mad(asfloat(0x3c810204u), (float(((v341 >> 23u) & 0x7fu))), -1.0f);
            float v360 = mad(asfloat(0x3c810204u), (float(((v341 >> 16u) & 0x7fu))), -1.0f);
            float v363 = (1.0f - abs(v360)) - abs(v356);
            uint v366 = asuint((saturate((-v353))));
            uint v367 = v366 ^ 2147483648u;
            bool v368 = 0.0f <= v346;
            float v371 = (asfloat((v368 ? v367 : v366))) + v346;
            uint v374 = asuint((saturate((-v363))));
            uint v375 = v374 ^ 2147483648u;
            bool v376 = 0.0f <= v356;
            float v379 = (asfloat((v376 ? v375 : v374))) + v356;
            bool v380 = 0.0f <= v350;
            float v383 = (asfloat((v380 ? v367 : v366))) + v350;
            bool v384 = 0.0f <= v360;
            float v387 = (asfloat((v384 ? v375 : v374))) + v360;
            float v390 = mad(v353, v353, (mad(v383, v383, (v371 * v371))));
            float v392 = rsqrt((max(v390, asfloat(0x00800000u))));
            float v393 = v392 * v353;
            bool v394 = v387 == 0.0f;
            float v397 = mad(v363, v363, (mad(v387, v387, (v379 * v379))));
            float v398 = rsqrt(v397);
            float v399 = v387 * v398;
            float v400 = v394 ? 0.0f : v399;
            bool v401 = v379 == 0.0f;
            float v402 = v379 * v398;
            float v403 = v401 ? 0.0f : v402;
            bool v404 = v363 == 0.0f;
            float v405 = v398 * v363;
            float v407 = v371 * v392;
            float v408 = v383 * v392;
            v483 = (v404 ? 0.0f : v405);
            v484 = v403;
            v485 = v393;
            v486 = v400;
            v487 = v407;
            v488 = v408;
        }
        Buf constants = cbv(t1_252.Load((v6.z >> 5u) << 2u));
        float3 defaults = asfloat(constants.L3(0u));
        float v503 = defaults.x;
        float v504 = defaults.z;
        Buf palette = buf(t1_252.Load(v17 + 288u));
        ByteAddressBuffer paletteData = ResourceDescriptorHeap[palette.slot];
        float v523 = asfloat(paletteData.Load(min(((record.x & 65535u) << 3u) + palette.base, 0x7fffffc0u)));
        Texture1D<float4> v527 = ResourceDescriptorHeap[textureSlot(instance.x)];
        uint v529 = dimensions(v527).x;
        // The object and projection descriptors are two words apart.
        uint3 matrices = t1_252.Load3(v45 + 20u);
        Buf objectMatrix = buf(matrices.x);
        float4 v543 = asfloat(objectMatrix.L4(0u));
        float v544 = v543.x;
        float v545 = v543.y;
        float v546 = v543.z;
        float v547 = v543.w;
        uint v548 = v529 - 1u;
        uint v552 = v548 & 65535u;
        bool v553 = v523 < 0.0f;
        float v554 = v553 ? v503 : v523;
        uint v555 = v552 + 1u;
        uint v556 = v555 & 7u;
        uint v558 = v555 >> (8u - v556);
        float4 v560 = asfloat(objectMatrix.L4(48u));
        float v561 = v560.x;
        float v562 = v560.y;
        float v563 = v560.z;
        float v564 = v560.w;
        Buf layersTable = buf(t1_252.Load(v17 + 12u));
        ByteAddressBuffer layerData = ResourceDescriptorHeap[layersTable.slot];
        float v583 = asfloat(layerData.Load(min(((v86 >> 16u) << 3u) + layersTable.base, 0x7fffffc0u)));
        uint v586 = uint((float(int(uint(v554)))));
        bool v587 = v586 >= v558;
        uint v588 = 0xffffffffu + v558;
        uint v590 = 256u >> v556;
        uint v593 = uint(mad(255.0f, v256, 0.5f));
        float4 v595 = v527.Load(int2((((v587 ? v588 : v586) * v590) + v593), 0u));
        float v596 = v595.x;
        float v597 = v595.y;
        float v598 = v595.z;
        float v599 = v595.w;
        float4 v601 = asfloat(objectMatrix.L4(16u));
        float v602 = v601.x;
        float v603 = v601.y;
        float v604 = v601.z;
        float v605 = v601.w;
        float4 v607 = asfloat(objectMatrix.L4(32u));
        float v608 = v607.x;
        float v609 = v607.y;
        float v610 = v607.z;
        float v611 = v607.w;
        float v614 = mad(v485, v485, (mad(v488, v488, (v487 * v487))));
        bool v615 = asfloat(0x3dcccccdu) > v614;
        float v616 = v615 ? 1.0f : v485;
        float v617 = v615 ? 0.0f : v488;
        float v619 = v615 ? 0.0f : v487;
        float v623 = mad(v610, v616, (mad(v604, v619, (v546 * v617))));
        float v624 = mad(v546, v546, (mad(v545, v545, (v544 * v544))));
        float v631 = mad(v483, v610, (mad(v604, v484, (v546 * v486))));
        float v632 = mad(v483, v609, (mad(v603, v484, (v545 * v486))));
        float v633 = mad(v483, v608, (mad(v602, v484, (v544 * v486))));
        float v636 = mad(v610, v206, (mad(v604, v207, (v546 * v208))));
        float v637 = v563 + v636;
        float v640 = mad(v609, v206, (mad(v603, v207, (v545 * v208))));
        float v641 = v562 + v640;
        float v644 = mad(v608, v206, (mad(v602, v207, (v544 * v208))));
        float v645 = v561 + v644;
        float v648 = mad(v609, v616, (mad(v603, v619, (v545 * v617))));
        float v652 = mad(v608, v616, (mad(v602, v619, (v544 * v617))));
        float v654 = mad(v623, v623, (mad(v652, v652, (v648 * v648))));
        float v656 = rsqrt((max(v654, asfloat(0x00800000u))));
        float v657 = v656 * v652;
        float v658 = v656 * v648;
        float v659 = v656 * v623;
        float3 layer0 = 1.0f;
        float3 layer1 = 1.0f;
        if (!(v583 < 0.0f))
        {
            float u = v583 + v273;
            Texture2D<float4> layers = ResourceDescriptorHeap[textureSlot(instance.y)];
            SamplerState layerSampler = SamplerDescriptorHeap[65u];
            layer0 = layers.SampleLevel(layerSampler, float2(u, mad(v280, 0.25f, 0.125f)), 0.0f).xyz;
            layer1 = layers.SampleLevel(layerSampler, float2(u, mad(v280, 0.25f, 0.625f)), 0.0f).xyz;
        }
        // Transform the vertex in the original multiply and mad order.
        float v699 = mad(v611, v206, (mad(v605, v207, (v547 * v208))));
        float v700 = v564 + v699;
        Buf projection = cbv(matrices.z);
        float4 v713 = asfloat(projection.L4(352u));
        float4 v719 = asfloat(projection.L4(368u));
        float4 v725 = asfloat(projection.L4(384u));
        float4 v731 = asfloat(projection.L4(400u));
        float v747 = mad(v725.w, v637, (mad(v719.w, v641, (v713.w * v645))));
        float v748 = mad(v731.x, v700, mad(v725.x, v637, (mad(v719.x, v641, (v713.x * v645)))));
        float v749 = mad(v731.y, v700, mad(v725.y, v637, (mad(v719.y, v641, (v713.y * v645)))));
        float v750 = mad(v731.z, v700, mad(v725.z, v637, (mad(v719.z, v641, (v713.z * v645)))));
        float v751 = mad(v731.w, v700, v747);
        uint v753 = record.y >> 16u;
        float3 uvRow0 = float3(1.0f, 0.0f, 0.0f);
        float3 uvRow1 = uvRow0;
        if (!(v504 < 0.0f))
        {
            uint offset = v753 * 96u + uint(v504) * 12u;
            Buf transform = buf(t1_252.Load(v17 + 184u));
            ByteAddressBuffer rows = ResourceDescriptorHeap[transform.slot];
            uvRow0 = asfloat(readRow(t1_255, rows, transform.slot, transform.base, offset));
            uvRow1 = asfloat(readRow(t1_255, rows, transform.slot, transform.base, offset + 48u));
        }
        float v792 = asfloat(v334);
        float v794 = asfloat(v333);
        float v795 = mad(uvRow0.x, v794, mad(uvRow0.y, v792, uvRow0.z));
        float v836 = mad(uvRow1.x, v794, mad(uvRow1.y, v792, uvRow1.z));
        float v837 = sqrt(v624);
        // These six varyings were rounded to binary16 before export.
        // Position, UV and TEXCOORD3 must retain all 32 bits.
        verts[gi].position = float4(v748, v749, v750, v751);
        verts[gi].uv = float2(v795, v836);
        verts[gi].t3 = float4(v645, v641, v637, 0.0f);
        verts[gi].color0 = halves(float4(v254, v255, v256, v257));
        verts[gi].color1 = halves(float4(v596, v597, v598, v599));
        verts[gi].t1 = halves(float4(v657, v658, v659, v837));
        float handedness = (v341 & (1u << 30u)) ? -1.0f : 1.0f;
        verts[gi].t4 = float4(halves(float3(v633, v632, v631)), handedness);
        verts[gi].t21 = halves(layer1);
        verts[gi].t14 = halves(layer0);
    }
}
