function [snrLinear, snrDB, fades] = generate_snr_profile(nRangeBins, baseSNRdB, stream, cfg)
%GENERATE_SNR_PROFILE Apply seeded, smooth sporadic SNR fades to a baseline profile.
arguments
	nRangeBins (1,1) double {mustBeInteger,mustBePositive}
	baseSNRdB (1,:) double
	stream (1,1) RandStream = RandStream.getGlobalStream
	cfg.fadeCount (1,1) double {mustBeInteger,mustBeNonnegative} = 5
	cfg.fadeDepthDB (1,2) double = [15 45]
	cfg.fadeWidthBins (1,2) double = [2 9]
end
arguments (Output)
	snrLinear (1,:) double
	snrDB (1,:) double
	fades (1,:) struct
end
if isscalar(baseSNRdB), snrDB = repmat(baseSNRdB,1,nRangeBins);
elseif numel(baseSNRdB) == nRangeBins, snrDB = reshape(baseSNRdB,1,[]);
else, error("baseSNRdB must be scalar or have one value per range bin."); end
fadeTemplate = struct("centerBin",0,"depthDB",0,"widthBins",0);
fades = repmat(fadeTemplate,1,cfg.fadeCount);
rangeBins = 1:nRangeBins;
for k = 1:cfg.fadeCount
	fades(k).centerBin = randi(stream,nRangeBins);
	fades(k).depthDB = cfg.fadeDepthDB(1) + rand(stream)*diff(cfg.fadeDepthDB);
	fades(k).widthBins = cfg.fadeWidthBins(1) + rand(stream)*diff(cfg.fadeWidthBins);
	snrDB = snrDB - fades(k).depthDB .* exp(-0.5*((rangeBins-fades(k).centerBin)./fades(k).widthBins).^2);
end
snrLinear = 10.^(snrDB/10);
end
