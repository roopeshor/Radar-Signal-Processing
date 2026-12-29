function [z, u, v, w, metadata] = generate_wind_profile_perlin(cfg)
%GENERATE_WIND_PROFILE_PERLIN Multi-octave 1-D Perlin UVW profile generator.
arguments
	cfg.nRangeBins (1,1) double {mustBeInteger,mustBePositive} = 173
	cfg.start_height (1,1) double = 0.315 % km
	cfg.end_height (1,1) double = 8.1 % km
	cfg.meanUVW (1,3) double = [0 0 0]
	cfg.amplitudeUVW (1,3) double = [8 7 1.5]
	cfg.knotSpacingBins (1,3) double {mustBePositive} = [22 30 16]
	cfg.octaves (1,1) double {mustBeInteger,mustBePositive} = 3
	cfg.stream (1,1) RandStream = RandStream.getGlobalStream
end
arguments (Output)
	z (1,:) double
	u (1,:) double
	v (1,:) double
	w (1,:) double
	metadata (1,1) struct
end
z = linspace(cfg.start_height,cfg.end_height,cfg.nRangeBins);
noise = zeros(3,cfg.nRangeBins);
for c = 1:3
	for octave = 0:cfg.octaves-1
		noise(c,:) = noise(c,:) + 0.5^octave .* synth.perlin.perlin_1d( ...
			cfg.nRangeBins,cfg.knotSpacingBins(c)/2^octave,cfg.stream);
	end
	noise(c,:) = noise(c,:) ./ max(std(noise(c,:)),eps);
end
u = cfg.meanUVW(1) + cfg.amplitudeUVW(1).*noise(1,:);
v = cfg.meanUVW(2) + cfg.amplitudeUVW(2).*noise(2,:);
w = cfg.meanUVW(3) + cfg.amplitudeUVW(3).*noise(3,:);
metadata = struct("generator","perlin", "meanUVW",cfg.meanUVW, ...
	"amplitudeUVW",cfg.amplitudeUVW, "knotSpacingBins",cfg.knotSpacingBins, ...
	"octaves",cfg.octaves, "noise",noise);
end
