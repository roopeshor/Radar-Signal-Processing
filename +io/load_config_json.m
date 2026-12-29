function cfg = load_config_json(source)
% Read a synth config file or JSON text and fill defaults.
arguments
	source (1,1) string
end
arguments (Output)
	cfg (1,1) struct
end
if isfile(source)
	fid = fopen(source,"r","n","UTF-8");
	if fid < 0, error("io:JsonOpenFailed","Could not open %s",source); end
	cleanup = onCleanup(@() fclose(fid));
	jsonText = fread(fid,Inf,"*char")';
	clear cleanup;
else
	jsonText = source;
end
decoded = jsondecode(jsonText);
if ~isstruct(decoded) || ~isscalar(decoded)
	error("io:InvalidConfigJson","Config JSON must decode to one object.");
end
% Earlier benchmark records wrapped their settings in a `config` field.
if isfield(decoded,"config") && isstruct(decoded.config) && isscalar(decoded.config)
	decoded = decoded.config;
end
decoded = migrate_legacy_perlin_config(decoded);
cfg = synth.utils.create_synth_cfg(decoded);
end

function cfg = migrate_legacy_perlin_config(old)
arguments
	old (1,1) struct
end
arguments (Output)
	cfg (1,1) struct
end
cfg = old;
if ~isfield(old,"wind") || ~isstruct(old.wind) || ...
		~isfield(old.wind,"meanUVW") || isfield(old.wind,"generator")
	return
end
base = synth.default_config();
cfg.wind = base.wind;
cfg.wind.generator = "perlin";
cfg.wind.perlin.meanUVW = reshape(old.wind.meanUVW,1,[]);
if isfield(old.wind,"amplitudeUVW"), cfg.wind.perlin.amplitudeUVW = reshape(old.wind.amplitudeUVW,1,[]); end
if isfield(old.wind,"knotSpacingBins"), cfg.wind.perlin.knotSpacingBins = reshape(old.wind.knotSpacingBins,1,[]); end
if isfield(old.wind,"octaves"), cfg.wind.perlin.octaves = old.wind.octaves; end
if isfield(old,"windSNRdB"), cfg.spectrum = base.spectrum; cfg.spectrum.baseSNRdB = [old.windSNRdB old.windSNRdB]; end
if isfield(old,"snrFades")
	cfg.spectrum.fadeCount = old.snrFades.count;
	cfg.spectrum.fadeDepthDB = reshape(old.snrFades.depthDB,1,[]);
	cfg.spectrum.fadeWidthBins = reshape(old.snrFades.widthBins,1,[]);
end
if isfield(old,"noisePower"), cfg.noisePower = old.noisePower; end
if isfield(old,"systemClutter")
	cfg.clutter.dcRelPower = double(old.systemClutter.enabled)*10^(old.systemClutter.powerDB/10);
	cfg.clutter.sigmaDCBins = [old.systemClutter.widthBins old.systemClutter.widthBins];
end
if isfield(old,"groundClutter")
	cfg.clutter.groundRelPower = double(old.groundClutter.enabled)*10^(old.groundClutter.powerDB/10);
	cfg.clutter.sigmaGCBins = [old.groundClutter.widthBins old.groundClutter.widthBins];
end
if isfield(old,"strayPeaks")
	cfg.strayPeaks.count = old.strayPeaks.count;
	cfg.strayPeaks.powerDB = reshape(old.strayPeaks.powerDB,1,[]);
	cfg.strayPeaks.dopplerWidthBins = reshape(old.strayPeaks.widthBins,1,[]);
	if isfield(old.strayPeaks,"frequencyFraction")
		cfg.strayPeaks.frequencyFraction = reshape(old.strayPeaks.frequencyFraction,1,[]);
	end
end
if isfield(old,"brightBands")
	cfg.brightBands.count = old.brightBands.count;
	cfg.brightBands.boostDB = reshape(old.brightBands.boostDB,1,[]);
	if isfield(old.brightBands,"heightM") && ~isempty(old.brightBands.heightM)
		[lo,hi,n] = altitude_geometry(cfg.altitudeRange);
		cfg.brightBands.heightBins = round(1+(old.brightBands.heightM-lo)/(hi-lo)*(n-1));
		cfg.brightBands.heightBins = min(n,max(1,reshape(cfg.brightBands.heightBins,1,[])));
	end
end
end

function [lo,hi,n] = altitude_geometry(altitudeRange)
arguments
	altitudeRange (1,1) string
end
arguments (Output)
	lo (1,1) double
	hi (1,1) double
	n (1,1) double
end
switch string(altitudeRange)
	case "middle", lo=3150; hi=20000; n=94;
	case "upper", lo=6030; hi=32000; n=73;
	otherwise, lo=315; hi=8100; n=173;
end
end
