// BINDS: 044deafba5013be1
// Form 0. Numbered values follow the unmasked DXIL listing.
// Build with -Gis and restore explicit FMad contraction as in build_gbuffer.py.
// Apply build_gbuffer.place_texcoord9 before assembly (TEXCOORD9 at 6.w).
#include "gbuffer_words.hlsli"

cbuffer CB0 : register(b0, space0) { uint4 root[5]; };
ByteAddressBuffer descriptors : register(t252, space1);
ByteAddressBuffer strides : register(t255, space1);
ByteAddressBuffer vertexData : register(t3, space1);
ByteAddressBuffer mesh : register(t0, space2);

float2 decodeUV(uint format, uint index, float scale)
{
    uint address = streamAddress(format, index);
    if ((format & 15u) == 2u)
        return vertexData.Load<float2>(address);
    uint pair = vertexData.Load(address);
    return scale * float2(unpackSigned(asuint(asint(pair << 16u) >> 16u)),
                          unpackSigned(asuint(asint(pair) >> 16u)));
}

struct Output {
    precise float4 pos : SV_Position;
    float4 color0 : COLOR0;
    float4 color1 : COLOR1;
    float4 t0 : TEXCOORD0;
    float3 t1 : TEXCOORD1;
    float4 t4 : TEXCOORD4;
    float3 t3 : TEXCOORD3;
    float t9 : TEXCOORD9;
    float4 t10 : TEXCOORD10;
};

// NVIDIA uses 32 lanes. DXC permits WaveSize only on compute and node entries.
[numthreads(128, 1, 1)]
[outputtopology("triangle")]
void main(uint tid : SV_GroupIndex, uint3 group : SV_GroupID,
          out vertices Output verts[128], out indices uint3 tris[128])
{
    uint rootOffset = root[4u].y;
    uint4 tables = root[(2u + rootOffset)];
    uint groupIndex = group.x & 33554431u;
    uint4 draw = root[(3u + rootOffset)];
    uint sceneTable = (tables.x >> 5u) << 2u;
    uint4 sceneViews = descriptors.Load4((sceneTable + 344u));
    ByteAddressBuffer v32 = ResourceDescriptorHeap[buf(sceneViews.x).slot];
    uint v35 = buf(sceneViews.x).base;
    uint v39 = v32.Load(((min((draw.z + 8u), (0x7fffffc0u - v35))) + v35));
    uint transformTable = (tables.y >> 5u) << 2u;
    uint v44 = descriptors.Load((transformTable + 4u));
    ByteAddressBuffer v52 = ResourceDescriptorHeap[buf(v44).slot];
    uint v57 = v52.Load((20u + (buf(v44).base)));
    ByteAddressBuffer v67 = ResourceDescriptorHeap[buf(sceneViews.w).slot];
    uint v70 = buf(sceneViews.w).base;
    uint2 v74 = v67.Load2(((min((v57 * 48u), (0x7fffffc0u - v70))) + v70));
    bool directIndex = (draw.y & 268435456u) == 0u;
    uint v84 = (root[(4u + rootOffset)]).z;
    uint meshBase = (v84 >> 28u) & 12u;
    uint2 meshHeader = mesh.Load2(meshBase);
    uint meshletIndex;
    if (directIndex) {
        meshletIndex = (select(((meshHeader.x & 131071u) > groupIndex), groupIndex, 0u));
    } else {
        Buffer<float4> v94 = ResourceDescriptorHeap[(draw.y & 1023u)];
        float4 v95 = v94.Load((((draw.y >> 6u) & 2097136u) + groupIndex));
        uint v98 = WaveReadLaneFirst(asuint(v95.x));
        meshletIndex = (v98 & 65535u);
    }
    uint v111 = meshletIndex << 4u;
    uint2 meshlet = mesh.Load2(((v111 | 12u) + meshBase));
    uint v125 = (meshlet.x >> 7u) & 0x7fu;
    uint vertexCount = (meshlet.x & 127u) + 1u;
    uint indexStart = ((meshHeader.x << 4u) & 2097136u) | 12u;

    // Launch the independent index path before any vertex decoding.
    uint primitiveCount = v125 + 1u;
    SetMeshOutputCounts(vertexCount, primitiveCount);
    if (tid < primitiveCount) {
        uint first = ((meshlet.x << 1u) & 65536u) | (meshlet.y >> 16u);
        uint word = mesh.Load(meshBase + indexStart + ((first + tid) << 2u));
        tris[tid] = triangleIndices(word, vertexCount);
    }

    if (tid < vertexCount) {
        uint4 streams = vertexData.Load4(0u);
        float4 origin = vertexData.Load<float4>(96u);
        float4 scaleAndUV = vertexData.Load<float4>(112u);
        uint v148 = asuint(origin.w);
        uint v157 = (tid << 1u) + ((((((meshlet.x << 2u) & 65536u) | (meshlet.y & 65535u)) << 1u) + indexStart) + (meshHeader.y << 2u));
        uint v161 = mesh.Load((min(((2147483644u & v157) + meshBase), 0x7fffffc0u)));
        bool v169 = v148 == 0u;
        uint vertexIndex = select((1u == ((v157 >> 1u) & 0x1u)), (v161 >> 16u), (65535u & v161));
        uint2 v174 = vertexData.Load2((streamAddress(streams.x, vertexIndex)));
        float v185 = mad((float((v174.y >> 16u))), scaleAndUV.z, origin.z);
        float v187 = mad((float((v174.x >> 8u))), scaleAndUV.x, origin.x);
        float v188 = mad((float(((v174.x & 255u) | ((v174.y << 8u) & 16776960u)))), scaleAndUV.y, origin.y);
        float v196, v197, v198;
        if (v169) {
            v196 = v187;
            v197 = v188;
            v198 = v185;
        } else {
            bool v190 = v148 == 1u;
            v196 = (select(v190, v187, v185));
            v197 = (select(v190, v185, v188));
            v198 = (select(v190, v188, v187));
        }
        uint colorAddress = streamAddress(streams.y, vertexIndex);
        float4 color;
        if ((streams.y & 15u) == 6u) {
            uint rgba = vertexData.Load(colorAddress);
            color = float4(unorm8(rgba & 255u), unorm8((rgba >> 8u) & 255u),
                           unorm8((rgba >> 16u) & 255u), unorm8(rgba >> 24u));
        } else {
            color = vertexData.Load<float4>(colorAddress);
        }
        float2 uv0 = decodeUV(streams.w, vertexIndex, scaleAndUV.w);
        float2 uv1 = decodeUV(vertexData.Load(16u), vertexIndex, scaleAndUV.w);

        // The sign bit selects the tangent-frame representation.
        uint v361 = vertexData.Load((streamAddress(streams.z, vertexIndex)));
        bool v363 = 0 > int(v361);
        float v503, v504, v505, v508;
        uint v506, v507;
        if (v363) {
            float v432 = mad(asfloat(0x3b002008u), (float((1023u & v361))), -1.0f);
            float v433 = mad(asfloat(0x3b002008u), (float(((v361 >> 10u) & 0x3ffu))), -1.0f);
            float v438 = (1.0f - abs(v432)) - abs(v433);
            uint v441 = asuint((saturate((-v438))));
            uint v442 = v441 ^ 0x80000000u;
            float v446 = (asfloat((select((0.0f <= v433), v442, v441)))) + v433;
            float v450 = (asfloat((select((0.0f <= v432), v442, v441)))) + v432;
            float v454 = mad((float(((v361 >> 20u) & 0x3ffu))), asfloat(0x3bc9422cu), asfloat(0xc0490fdbu));
            float v457 = rsqrt((mad(v438, v438, (mad(v450, v450, (v446 * v446))))));
            float v460 = mad(v454, asfloat(0x3e22f983u), (-(trunc((asfloat(0x3e22f983u) * v454)))));
            float v463 = select((v438 == 0.0f), 0.0f, (v457 * v438));
            float v467 = select((v446 == 0.0f), 0.0f, (v446 * v457));
            float v470 = (v460 - round(v460)) * asfloat(0x40c90fdbu);
            float v471 = sin(v470);
            float v474 = select((v450 == 0.0f), 0.0f, (v450 * v457));
            float v477 = cos(v470);
            float v478 = select((0.0f <= v463), 1.0f, -1.0f);
            float v480 = v478 * v474;
            float v482 = 1.0f / mad(v457, v438, v478);
            float v485 = select((v467 == 0.0f), 0.0f, (v467 * v482));
            float v489 = v485 * v474;
            float v497 = mad((mad((select((v474 == 0.0f), 0.0f, (v482 * v474))), v480, -1.0f)), v477, (-(v489 * v471)));
            v503 = v497;
            v504 = (mad((v478 * v489), v477, (-((mad(v485, v467, (-v478))) * v471))));
            v505 = (mad(v480, v477, (-(v467 * v471))));
            v506 = asuint(v474);
            v507 = asuint(v463);
            v508 = v467;
        } else {
            float v372 = mad(asfloat(0x3c008081u), (float((v361 & 255u))), -1.0f);
            float v374 = mad(asfloat(0x3c008081u), (float(((v361 >> 8u) & 0xffu))), -1.0f);
            float v375 = mad(asfloat(0x3c810204u), (float(((v361 >> 16u) & 0x7fu))), -1.0f);
            float v378 = mad(asfloat(0x3c810204u), (float(((v361 >> 23u) & 0x7fu))), -1.0f);
            float v383 = (1.0f - abs(v372)) - abs(v374);
            float v385 = (1.0f - abs(v375)) - abs(v378);
            uint v388 = asuint((saturate((-v383))));
            uint v391 = asuint((saturate((-v385))));
            uint v392 = v388 ^ 0x80000000u;
            float v396 = (asfloat((select((0.0f <= v374), v392, v388)))) + v374;
            uint v397 = v391 ^ 0x80000000u;
            float v401 = (asfloat((select((0.0f <= v378), v397, v391)))) + v378;
            float v405 = (asfloat((select((0.0f <= v372), v392, v388)))) + v372;
            float v409 = (asfloat((select((0.0f <= v375), v397, v391)))) + v375;
            float v415 = max((mad(v383, v383, (mad(v405, v405, (v396 * v396))))), asfloat(0x00800000u));
            float v416 = rsqrt(v415);
            float v417 = max((mad(v385, v385, (mad(v409, v409, (v401 * v401))))), asfloat(0x00800000u));
            float v418 = rsqrt(v417);
            v503 = (v409 * v418);
            v504 = (v401 * v418);
            v505 = (v418 * v385);
            v506 = (asuint((v405 * v416)));
            v507 = (asuint((v416 * v383)));
            v508 = (v396 * v416);
        }
        uint v510 = v74.y >> 16u;
        float v512 = v508 * v508;
        float v513 = asfloat(v506);
        uint v515 = (v361 >> 30u) & 0x1u;
        float v516 = asfloat(v507);
        bool v518 = asfloat(0x3dcccccdu) > (mad(v516, v516, mad(v513, v513, v512)));
        uint3 transforms = descriptors.Load3(transformTable + 12u);
        uint v521 = transforms.y;
        ByteAddressBuffer v528 = ResourceDescriptorHeap[buf(v521).slot];
        uint v531 = buf(v521).base;
        float4 v533 = v528.Load<float4>((112u + v531));
        float4 v539 = v528.Load<float4>((80u + v531));
        float4 v545 = v528.Load<float4>((96u + v531));
        float4 v550 = v528.Load<float4>(v531);
        float4 v556 = v528.Load<float4>((16u + v531));
        float4 v562 = v528.Load<float4>((32u + v531));
        float4 v568 = v528.Load<float4>((48u + v531));
        float4 v574 = v528.Load<float4>((64u + v531));
        uint v579 = transforms.z;
        uint v584 = cbv(v579).base;
        ByteAddressBuffer v587 = ResourceDescriptorHeap[buf(v579).slot];
        float4 v589 = v587.Load<float4>((v584 + 352u));
        float4 v595 = v587.Load<float4>((v584 + 368u));
        float4 v601 = v587.Load<float4>((v584 + 384u));
        float4 v607 = v587.Load<float4>((v584 + 400u));
        uint v612 = select(v518, 0u, v506);
        float v613 = select(v518, 0.0f, v508);
        uint v614 = select(v518, 1065353216u, v507);
        float v616 = v550.z * v503;
        uint v618 = descriptors.Load((sceneTable + 292u));
        ByteAddressBuffer v626 = ResourceDescriptorHeap[buf(v618).slot];
        uint v631 = min((((v74.x & 65535u) << 3u) + (buf(v618).base)), 0x7fffffc0u);
        float v632 = v626.Load<float>(v631);
        uint v636 = descriptors.Load(((tables.z >> 5u) << 2u));
        uint uvBase = cbv(v636).base;
        ByteAddressBuffer uvParams = ResourceDescriptorHeap[buf(v636).slot];
        float3 v646 = uvParams.Load<float3>(uvBase);
        float v649 = v550.z * v198;
        float v651 = mad(v556.z, v504, v616);
        float v652 = v574.y * v198;
        float v653 = v574.z * v198;
        float v654 = mad(v556.z, v197, v649);
        float v655 = mad(v550.z, v550.z, (mad(v550.y, v550.y, (v550.x * v550.x))));
        float v656 = mad(v505, v562.z, v651);
        float v657 = mad(v539.y, v197, v652);
        float v658 = mad(v539.z, v197, v653);
        float v659 = mad(v562.z, v196, v654);
        float v660 = v550.x * v503;
        float v661 = mad(v545.y, v196, v657);
        float v662 = mad(v545.z, v196, v658);
        float v663 = mad(v556.x, v504, v660);
        float v665 = v533.y + v661;
        float v666 = v533.z + v662;
        bool identityUV = v646.z < 0.0f;
        float v668 = mad(v505, v562.x, v663);
        float v669 = v550.y * v503;
        float v670 = v550.x * v198;
        float v671 = mad(v556.y, v504, v669);
        float v672 = mad(v556.x, v197, v670);
        float v673 = mad(v505, v562.y, v671);
        float v674 = mad(v562.x, v196, v672);
        Texture1D<float4> v678 = ResourceDescriptorHeap[textureSlot(v39)];
        uint4 v679 = dimensions(v678);
        uint v681 = v679.x - 1u;
        float v683 = v568.x + v674;
        uint v690 = uint((float(int((uint((select((v632 < 0.0f), v646.x, v632))))))));
        uint v694 = ((v681 & 3u) | (((v681 >> 2u) & 0x3fffu) << 2u)) + 1u;
        uint v695 = v694 & 7u;
        uint v698 = v694 >> (8u - v695);
        float v703 = mad(255.0f, color.z, 0.5f);
        uint v705 = ((select((v690 >= v698), (0xffffffffu + v698), v690)) * (256u >> v695)) + uint(v703);
        float v706 = v568.z + v659;
        float v707 = v550.w * v198;
        float4 v708 = v678.Load(int2(v705, 0u));
        float v713 = v550.y * v198;
        float v714 = mad(v556.w, v197, v707);
        float4 v716 = v587.Load<float4>((v584 + 416u));
        float4 v722 = v587.Load<float4>((v584 + 432u));
        float4 v728 = v587.Load<float4>((v584 + 448u));
        float4 v734 = v587.Load<float4>((v584 + 464u));
        float v739 = mad(v556.y, v197, v713);
        float v740 = mad(v562.w, v196, v714);
        float v741 = mad(v562.y, v196, v739);
        float v742 = v568.w + v740;
        float v744 = v568.y + v741;
        float v753 = mad(v607.x, v742, (mad(v601.x, v706, (mad(v595.x, v744, (v589.x * v683))))));
        float v754 = mad(v607.y, v742, (mad(v601.y, v706, (mad(v595.y, v744, (v589.y * v683))))));
        float v755 = mad(v607.z, v742, (mad(v601.z, v706, (mad(v595.z, v744, (v589.z * v683))))));
        float v756 = mad(v607.w, v742, (mad(v601.w, v706, (mad(v595.w, v744, (v589.w * v683))))));
        float v757 = v574.x * v198;
        float v758 = v574.w * v198;
        float v759 = mad(v539.x, v197, v757);
        float v760 = mad(v539.w, v197, v758);
        float v761 = mad(v545.x, v196, v759);
        float v762 = mad(v545.w, v196, v760);
        float v763 = v533.x + v761;
        float v764 = v533.w + v762;
        float v769 = asfloat(v612);
        float v782 = mad(v764, v734.x, (mad(v728.x, v666, (mad(v722.x, v665, (v716.x * v763))))));
        float v783 = mad(v734.y, v764, (mad(v728.y, v666, (mad(v722.y, v665, (v716.y * v763))))));
        float v784 = mad(v734.z, v764, (mad(v728.z, v666, (mad(v722.z, v665, (v716.z * v763))))));
        float v785 = mad(v734.w, v764, (mad(v728.w, v666, (mad(v722.w, v665, (v716.w * v763))))));
        float v787 = asfloat(v614);
        float v788 = mad(v562.y, v787, (mad(v556.y, v613, (v550.y * v769))));
        float v789 = mad(v562.x, v787, (mad(v556.x, v613, (v550.x * v769))));
        float v792 = mad(v562.z, v787, (mad(v556.z, v613, (v550.z * v769))));
        float v795 = rsqrt((mad(v792, v792, (mad(v789, v789, (v788 * v788))))));
        float v796 = v795 * v789;
        float v797 = v795 * v788;
        float v798 = v795 * v792;

        // The two UV sets share affine rows. readRow preserves the stride
        // and per-word address clamp for short or boundary views.
        float3 rowU = float3(1, 0, 0);
        float3 rowV = float3(0, 1, 0);
        if (!identityUV) {
            Buf table = buf(descriptors.Load(sceneTable + 192u));
            ByteAddressBuffer rows = ResourceDescriptorHeap[table.slot];
            uint offset = v510 * 96u + uint(v646.z) * 12u;
            rowU = asfloat(readRow(strides, rows, table.slot, table.base, offset));
            rowV = asfloat(readRow(strides, rows, table.slot, table.base, offset + 48u));
        }
        float2 primary = float2(mad(rowU.x, uv0.x, mad(rowU.y, uv0.y, rowU.z)),
                                mad(rowV.x, uv0.x, mad(rowV.y, uv0.y, rowV.z)));
        float2 secondary = uv1;
        if (uvParams.Load<float>(uvBase + 92u) != 0.0f) {
            secondary = float2(mad(rowU.x, secondary.x, mad(rowU.y, secondary.y, rowU.z)),
                               mad(rowV.x, secondary.x, mad(rowV.y, secondary.y, rowV.z)));
        }
        bool v982 = 1u == v515;
        float v984 = sqrt(v655);
        uint v995 = transforms.x;
        ByteAddressBuffer v1002 = ResourceDescriptorHeap[buf(v995).slot];
        float2 v1007 = v1002.Load<float2>((68u + (buf(v995).base)));
        float v1010 = v1007.x * (v782 * 0.5f);
        float v1011 = v1007.y * (-0.5f * v783);

        verts[tid].pos = float4(v753, v754, v755, v756);
        verts[tid].color0 = color;
        verts[tid].color1 = v708;
        verts[tid].t0 = float4(primary, secondary);
        verts[tid].t1 = halves(float3(v796, v797, v798));
        verts[tid].t4 = float4(halves(float3(v673, v668, v656)), v982 ? -1.0f : 1.0f);
        verts[tid].t3 = float3(v683, v744, v706);
        verts[tid].t9 = v984;
        verts[tid].t10 = float4(v1010, v1011, v784, v785);
    }
}
