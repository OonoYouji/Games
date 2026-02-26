
struct VertexInput {
	
	float4 position;
	float2 texcoord;
	float3 normal;
};

struct VertexOutput {
	
	float4 position;
	float2 texcoord;
	float3 normal;
};

struct ModelInformation {
	
	uint numVertices;
};

struct WaveParameters {
	
	float time;       // ŠÔ•Ï”
	float amplitude;  // ”g‚ÌU•
	float frequency;  // ”g‚Ìü”g”
	float speed;      // ”g‚Ì‘¬“x
	float wavelength; // ”g’·
};

StructuredBuffer<VertexInput> gInputVertices : register(t0);
RWStructuredBuffer<VertexOutput> gOutputVertices : register(u0);

ConstantBuffer<WaveParameters> gWaveParameters : register(b0);
ConstantBuffer<ModelInformation> gModelInformation : register(b1);

float getWaveHeight(float3 pos, float t) {

	float waveH = 0.0f;

	// ”g1
	waveH += gWaveParameters.amplitude
	* sin((pos.x / gWaveParameters.wavelength)
	+ (t * gWaveParameters.speed))
	* gWaveParameters.frequency;

	// ”g2
	waveH += gWaveParameters.amplitude * 0.8f
	* sin((pos.z / (gWaveParameters.wavelength * 1.2f))
	+ (t * gWaveParameters.speed * 1.2f))
	* (gWaveParameters.frequency * 1.1f);

	// ”g3
	waveH += gWaveParameters.amplitude * 0.5f
	* sin(((pos.x + pos.z) / (gWaveParameters.wavelength * 2.0f))
	+ (t * gWaveParameters.speed * 0.5f))
	* (gWaveParameters.frequency * 2.0f);

	return waveH;
}

[numthreads(1024, 1, 1)]
void main(uint3 DTid : SV_DispatchThreadID) {
	
	// ’¸“_ƒCƒ“ƒfƒbƒNƒX
	uint vertexIndex = DTid.x;
	// ”ÍˆÍŠO‰ñ”ğ
	if (vertexIndex < gModelInformation.numVertices) {
		
		VertexInput input = gInputVertices[vertexIndex];
		
		//===================================================================*/
		/// Position‚ÌŒvZ
		
		float3 originalPos = input.position.xyz;

		// •¡‡”g‚Ì‚‚³‚ğŒvZ
		float waveHeight = getWaveHeight(originalPos, gWaveParameters.time);

		// Y•ûŒü‚É•ÏˆÊ‚ğ‰Á‚¦‚é
		float3 displacedPos = originalPos;
		displacedPos.y += waveHeight;

		// o—Í’¸“_‚ÌÀ•Wİ’è
		gOutputVertices[vertexIndex].position = float4(displacedPos, 1.0f);
		
		//===================================================================*/
		/// Texcoord
		
		gOutputVertices[vertexIndex].texcoord = input.texcoord;
		
		//===================================================================*/
		/// Normal‚ÌŒvZ
		
		// –@ü‚ğ‹ß—‚·‚é‚½‚ß‚É”÷¬‚È·•ª‚Å‚‚³‚ğ’²‚×‚é
		float epsilon = 0.01f;

		// Œ³‚ÌˆÊ’u‚Å‚Ì‚‚³
		float centerHeight = getWaveHeight(originalPos, gWaveParameters.time);

		// +X•ûŒü‚É‚í‚¸‚©‚É‚¸‚ç‚µ‚½‚Æ‚«‚Ì‚‚³
		float3 posX = originalPos;
		posX.x += epsilon;
		float heightX = getWaveHeight(posX, gWaveParameters.time);

		// +Z•ûŒü‚É‚í‚¸‚©‚É‚¸‚ç‚µ‚½‚Æ‚«‚Ì‚‚³
		float3 posZ = originalPos;
		posZ.z += epsilon;
		float heightZ = getWaveHeight(posZ, gWaveParameters.time);

		// ”÷¬•ÏˆÊŒã‚ÌÀ•W
		float3 dispCenter = float3(originalPos.x, centerHeight, originalPos.z);
		float3 dispX = float3(posX.x, heightX, posX.z);
		float3 dispZ = float3(posZ.x, heightZ, posZ.z);

		float3 tangentX = normalize(dispX - dispCenter);
		float3 tangentZ = normalize(dispZ - dispCenter);

		float3 normal = normalize(cross(tangentZ, tangentX));

		// o—Í–@ü
		gOutputVertices[vertexIndex].normal = normal;
		
	}
}