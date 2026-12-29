function peaks = make_stray_peak_pts(cfg, nRangeBins, nFFT, stream)
% Make and record localized off-zero Doppler interference.
arguments (Input)
	cfg (1,1) StrayPeakConfig
	nRangeBins (1,1) double {mustBeInteger,mustBePositive}
	nFFT (1,1) double {mustBeInteger,mustBePositive}
	stream (1,1) RandStream = RandStream.getGlobalStream
end
arguments (Output)
	peaks (1,:) struct
end
template = struct( ...
	"centerBin", 0, ...
	"heightWidthBins", 0, ...
	"frequencyBin", 0, ...
	"frequencyFraction", 0, ...
	"dopplerWidthBins", 0, ...
	"powerDB", 0 ...
);
peaks = repmat(template,1,cfg.count);
for k = 1:cfg.count
	peaks(k).centerBin = randi(stream, nRangeBins);
	peaks(k).heightWidthBins = utils.randr(stream, cfg.heightWidthBins);
	peaks(k).frequencyFraction = utils.randr(stream, cfg.frequencyFraction);
	peaks(k).frequencyBin = nFFT/2 + peaks(k).frequencyFraction*nFFT/2;
	peaks(k).dopplerWidthBins = utils.randr(stream, cfg.dopplerWidthBins);
	peaks(k).powerDB = utils.randr(stream, cfg.powerDB);
end
end
