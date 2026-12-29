function peaks = generate_stray_peaks(nRangeBins, nFFT, stream, cfg)
%GENERATE_STRAY_PEAKS Make and record localized off-zero Doppler interference.
arguments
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
template = struct("centerBin",0,"heightWidthBins",0,"frequencyBin",0, ...
	"frequencyFraction",0,"dopplerWidthBins",0,"powerDB",0);
peaks = repmat(template,1,cfg.count);
for k = 1:cfg.count
	peaks(k).centerBin = randi(stream,nRangeBins);
	peaks(k).heightWidthBins = sample_range(stream,cfg.heightWidthBins);
	peaks(k).frequencyFraction = sample_range(stream,cfg.frequencyFraction);
	peaks(k).frequencyBin = nFFT/2 + peaks(k).frequencyFraction*nFFT/2;
	peaks(k).dopplerWidthBins = sample_range(stream,cfg.dopplerWidthBins);
	peaks(k).powerDB = sample_range(stream,cfg.powerDB);
end
end
function value = sample_range(stream,limits)
arguments (Input)
	stream (1,1) RandStream
	limits (1,2) double
end
arguments (Output)
	value (1,1) double
end
value = limits(1) + rand(stream)*(limits(2)-limits(1));
end
