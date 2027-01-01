function cfg = load_config_json(source)
%IO.LOAD_CONFIG_JSON Read JSON and return a mutable Config object.
arguments (Input)
	source (1,1) string
end
arguments (Output)
	cfg (1,1) Config
end
if isfile(source)
	fid = fopen(source,"r","n","UTF-8");
	if fid < 0, error("io:JsonOpenFailed","Could not open %s",source); end
	cleanup = onCleanup(@() fclose(fid));
	jsonText = fread(fid,Inf,"*char")';
else
	jsonText = source;
end
decoded = jsondecode(jsonText);
if ~isstruct(decoded) || ~isscalar(decoded)
	error("io:InvalidConfigJson","Config JSON must decode to one object.");
end
if isfield(decoded,"config") && isstruct(decoded.config)
	decoded = decoded.config;
end
decoded = migrate_legacy_perlin_config(decoded);
cfg = utils.create_synth_cfg(decoded);
end

function cfg = migrate_legacy_perlin_config(old)
arguments (Input)
	old (1,1) struct
end
arguments (Output)
	cfg (1,1) struct
end
cfg = old;
if ~isfield(old,"wind") || ~isstruct(old.wind) || ...
		~isfield(old.wind,"meanUVW") || isfield(old.wind,"generator")
	return;
end
defaultCfg = synth.default_config();
base = defaultCfg.toStruct();
cfg.wind = base.wind;
cfg.wind.generator = "perlin";
cfg.wind.perlin.meanUVW = reshape(old.wind.meanUVW,1,[]);
cfg.clutter = base.clutter;
if isfield(old.wind,"amplitudeUVW"), cfg.wind.perlin.amplitudeUVW = reshape(old.wind.amplitudeUVW,1,[]); end
if isfield(old.wind,"knotSpacingBins"), cfg.wind.perlin.knotSpacingBins = reshape(old.wind.knotSpacingBins,1,[]); end
if isfield(old.wind,"octaves"), cfg.wind.perlin.octaves = old.wind.octaves; end
if isfield(old,"windSNRdB")
	cfg.spectrum = base.spectrum;
	cfg.spectrum.baseSNRdB = [old.windSNRdB old.windSNRdB];
end
if isfield(old,"snrFades")
	cfg.spectrum.fadeCount = old.snrFades.count;
	cfg.spectrum.fadeDepthDB = reshape(old.snrFades.depthDB,1,[]);
	cfg.spectrum.fadeWidthBins = reshape(old.snrFades.widthBins,1,[]);
end
if isfield(old,"noisePower"), cfg.spectrum.noisePower = old.noisePower; end
if isfield(old,"systemClutter")
	cfg.clutter.system.relativePower = double(old.systemClutter.enabled)*10^(old.systemClutter.powerDB/10);
	cfg.clutter.system.sigmaBins = [old.systemClutter.widthBins old.systemClutter.widthBins];
end
if isfield(old,"groundClutter")
	cfg.clutter.gc_relativePower = double(old.groundClutter.enabled)*10^(old.groundClutter.powerDB/10);
	cfg.clutter.gc_sigmaBins = [old.groundClutter.widthBins old.groundClutter.widthBins];
end
if isfield(old,"strayPeaks")
	cfg.clutter.strayPeaks = old.strayPeaks;
	if isfield(old.strayPeaks,"widthBins")
		cfg.clutter.strayPeaks.dopplerWidthBins = reshape(old.strayPeaks.widthBins,1,[]);
		cfg.clutter.strayPeaks = rmfield(cfg.clutter.strayPeaks,"widthBins");
	end
end
if isfield(old,"brightBands")
	if isfield(old.brightBands,"count"), cfg.clutter.bb_count = old.brightBands.count; end
	if isfield(old.brightBands,"boostDB"), cfg.clutter.bb_boostDB = reshape(old.brightBands.boostDB,1,[]); end
	if isfield(old.brightBands,"heightM") && ~isempty(old.brightBands.heightM)
		[lo,hi,n] = altitude_geometry(string(old.altitudeRange));
		cfg.clutter.bb_heightBins = round(1+(old.brightBands.heightM-lo)/(hi-lo)*(n-1));
		cfg.clutter.bb_heightBins = min(n,max(1,reshape(cfg.clutter.bb_heightBins,1,[])));
	end
end
end

function [lo,hi,n] = altitude_geometry(altitudeRange)
arguments
	altitudeRange (1,1) string
end
switch altitudeRange
	case "middle", lo=3150; hi=20000; n=94;
	case "upper", lo=6030; hi=32000; n=73;
	otherwise, lo=315; hi=8100; n=173;
end
end
