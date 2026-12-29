function [z, u, v, w, metadata] = generate_wind_profile_perlin(clutterConfig, nRangeBins, startHeightKm, endHeightKm, stream)
%GENERATE_WIND_PROFILE_PERLIN Multi-octave 1-D Perlin UVW profile generator.
arguments (Input)
	clutterConfig (1,1) ClutterConfig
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
	for octave = 0:clutterConfig.pn_octaves-1
		noise(c,:) = noise(c,:) + 0.5^octave .* synth.perlin.perlin_1d( ...
			nRangeBins,clutterConfig.pn_knotSpacingBins(c)/2^octave,stream);
	end
	noise(c,:) = noise(c,:) ./ max(std(noise(c,:)),eps);
end
u = clutterConfig.pn_meanUVW(1) + clutterConfig.pn_amplitudeUVW(1).*noise(1,:);
v = clutterConfig.pn_meanUVW(2) + clutterConfig.pn_amplitudeUVW(2).*noise(2,:);
w = clutterConfig.pn_meanUVW(3) + clutterConfig.pn_amplitudeUVW(3).*noise(3,:);
metadata = struct("generator","perlin", "meanUVW",clutterConfig.pn_meanUVW, ...
	"amplitudeUVW",clutterConfig.pn_amplitudeUVW, ...
	"knotSpacingBins",clutterConfig.pn_knotSpacingBins, ...
	"octaves",clutterConfig.pn_octaves, "noise",noise);
end
