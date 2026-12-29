function cfg = merge_config_defaults(cfg)
%MERGE_CONFIG_DEFAULTS Fill a decoded user config with current optional defaults.
arguments
	cfg (1,1) struct
end
arguments (Output)
	cfg (1,1) struct
end
cfg = merge(synth.default_config(),cfg);
cfg.altitudeRange = string(cfg.altitudeRange);
cfg.rngAlgorithm = string(cfg.rngAlgorithm);
cfg.wind.generator = string(cfg.wind.generator);
cfg.wind.perlin.meanUVW = reshape(cfg.wind.perlin.meanUVW,1,[]);
cfg.wind.perlin.amplitudeUVW = reshape(cfg.wind.perlin.amplitudeUVW,1,[]);
cfg.wind.perlin.knotSpacingBins = reshape(cfg.wind.perlin.knotSpacingBins,1,[]);
cfg.spectrum.baseSNRdB = reshape(cfg.spectrum.baseSNRdB,1,[]);
cfg.spectrum.fadeDepthDB = reshape(cfg.spectrum.fadeDepthDB,1,[]);
cfg.spectrum.fadeWidthBins = reshape(cfg.spectrum.fadeWidthBins,1,[]);
cfg.clutter.sigmaDCBins = reshape(cfg.clutter.sigmaDCBins,1,[]);
cfg.clutter.sigmaGCBins = reshape(cfg.clutter.sigmaGCBins,1,[]);
if ~isempty(cfg.brightBands.heightBins)
	cfg.brightBands.heightBins = reshape(cfg.brightBands.heightBins,1,[]);
else
	cfg.brightBands.heightBins = [];
end
cfg.brightBands.thicknessBins = reshape(cfg.brightBands.thicknessBins,1,[]);
cfg.brightBands.boostDB = reshape(cfg.brightBands.boostDB,1,[]);
cfg.strayPeaks.powerDB = reshape(cfg.strayPeaks.powerDB,1,[]);
cfg.strayPeaks.heightWidthBins = reshape(cfg.strayPeaks.heightWidthBins,1,[]);
cfg.strayPeaks.dopplerWidthBins = reshape(cfg.strayPeaks.dopplerWidthBins,1,[]);
cfg.strayPeaks.frequencyFraction = reshape(cfg.strayPeaks.frequencyFraction,1,[]);
end
function out = merge(base,override)
arguments (Input)
	base (1,1) struct
	override (1,1) struct
end
arguments (Output)
	out (1,1) struct
end
out = base;
fields = fieldnames(override);
for k = 1:numel(fields)
	name = fields{k};
	if isfield(base,name) && isstruct(base.(name)) && isscalar(base.(name)) && ...
			isstruct(override.(name)) && isscalar(override.(name))
		out.(name) = merge(base.(name),override.(name));
	else
		out.(name) = override.(name);
	end
end
end
