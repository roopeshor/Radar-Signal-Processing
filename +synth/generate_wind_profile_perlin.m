function [z, u, v, w, metadata] = generate_wind_profile_perlin(perlinConfig, nRangeBins, startHeightKm, endHeightKm, stream)
% Multi-octave 1-D Perlin UVW profile generator.
arguments (Input)
	perlinConfig (1,1) PerlinWindConfig
	nRangeBins (1,1) double {mustBeInteger,mustBePositive}
	startHeightKm (1,1) double
	endHeightKm (1,1) double
	stream (1,1) RandStream
end
arguments (Output)
	z (1,:) double
	u (1,:) double
	v (1,:) double
	w (1,:) double
	metadata (1,1) struct
end
z = linspace(startHeightKm,endHeightKm,nRangeBins);
noise = zeros(3,nRangeBins);
for c = 1:3
	for octave = 0:perlinConfig.octaves-1
		noise(c,:) = noise(c,:) + 0.5^octave .* synth.perlin.perlin_1d( ...
			nRangeBins,perlinConfig.knotSpacingBins(c)/2^octave,stream);
	end
	noise(c,:) = noise(c,:) ./ max(std(noise(c,:)),eps);
end
u = perlinConfig.meanUVW(1) + perlinConfig.amplitudeUVW(1).*noise(1,:);
v = perlinConfig.meanUVW(2) + perlinConfig.amplitudeUVW(2).*noise(2,:);
w = perlinConfig.meanUVW(3) + perlinConfig.amplitudeUVW(3).*noise(3,:);
metadata = struct("generator","perlin", "meanUVW",perlinConfig.meanUVW, ...
	"amplitudeUVW",perlinConfig.amplitudeUVW, ...
	"knotSpacingBins",perlinConfig.knotSpacingBins, ...
	"octaves",perlinConfig.octaves, "noise",noise);
end
