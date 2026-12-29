function [snrLinear, snrDB, fades] = make_snr_profile(nRangeBins, cfg, stream)
% Apply seeded, smooth sporadic SNR fades to a baseline profile.
arguments (Input)
	nRangeBins (1,1) double {mustBeInteger,mustBePositive}
	cfg (1,1) SpectrumConfig
	stream (1,1) RandStream = RandStream.getGlobalStream
end
arguments (Output)
	snrLinear (1,:) double
	snrDB (1,:) double
	fades (1,:) struct
end

if isscalar(cfg.baseSNRdB)
	snrDB = repmat(cfg.baseSNRdB,1,nRangeBins);
elseif numel(cfg.baseSNRdB) == nRangeBins
	snrDB = reshape(cfg.baseSNRdB,1,[]);
else
	snrDB = linspace(cfg.baseSNRdB(1),cfg.baseSNRdB(end),nRangeBins);
end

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
