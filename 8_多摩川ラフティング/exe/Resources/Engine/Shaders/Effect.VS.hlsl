
//============================================================================*/
//	include
//============================================================================*/
#include "Effect.hlsli"

//============================================================================*/
//	Effect VS
//============================================================================*/

struct TransformationMatrix {

	float4x4 WVP;
};

struct VertexShaderInput {

	float4 position : POSITION0;
	float2 texcoord : TEXCOORD0;
	float3 normal : NORMAL0;
};

ConstantBuffer<TransformationMatrix> gTransformationMatirx : register(b0);

VertexShaderOutput main(VertexShaderInput input) {

	VertexShaderOutput output;

	output.position = mul(input.position, gTransformationMatirx.WVP);
	output.texcoord = input.texcoord;

	return output;
}