function peaks = make_stray_peak_pts(nRangeBins, nFFT, stream, cfg)
% Make and record localized off-zero Doppler interference.
arguments (Input)
	nRangeBins (1,1) double {mustBeInteger,mustBePositive}
	nFFT (1,1) double {mustBeInteger,mustBePositive}
	stream (1,1) RandStream = RandStream.getGlobalStream
	cfg.count (1,1) double {mustBeInteger,mustBeNonnegative} = 0
	cfg.powerDB (1,2) double = [10 30]
	cfg.heightWidthBins (1,2) double = [1 5]
	cfg.dopplerWidthBins (1,2) double = [1 4]
	cfg.frequencyFraction (1,2) double = [-0.9 0.9]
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
