function cfg = create_synth_cfg(input)
%UTILS.CREATE_SYNTH_CFG Normalize a composed Config or decoded JSON struct.
arguments (Input)
	input
end
arguments (Output)
	cfg (1,1) Config
end
if isa(input,"Config")
	cfg = input;
	return;
end
if ~isstruct(input) || ~isscalar(input)
	error("synth:InvalidConfig","Synthesis config must be a Config or scalar struct.");
end

defaultCfg = synth.default_config();
base = defaultCfg.toStruct();
input = migrate_legacy_fields(input);
values = merge_struct(base,input);
values.wind.generator = string(values.wind.generator);
values.spectrum.baseSNRdB = reshape(values.spectrum.baseSNRdB,1,[]);
values.spectrum.sigmaV = reshape(values.spectrum.sigmaV,1,[]);
values.spectrum.fadeDepthDB = reshape(values.spectrum.fadeDepthDB,1,[]);
values.spectrum.fadeWidthBins = reshape(values.spectrum.fadeWidthBins,1,[]);
values.clutter.system.sigmaBins = reshape(values.clutter.system.sigmaBins,1,[]);
values.clutter.bb_heightBins = reshape(values.clutter.bb_heightBins,1,[]);
values.clutter.bb_thicknessBins = reshape(values.clutter.bb_thicknessBins,1,[]);
values.clutter.bb_boostDB = reshape(values.clutter.bb_boostDB,1,[]);
values.clutter.gc_sigmaBins = reshape(values.clutter.gc_sigmaBins,1,[]);
values.clutter.pn_meanUVW = reshape(values.clutter.pn_meanUVW,1,[]);
values.clutter.pn_amplitudeUVW = reshape(values.clutter.pn_amplitudeUVW,1,[]);
values.clutter.pn_knotSpacingBins = reshape(values.clutter.pn_knotSpacingBins,1,[]);
values.clutter.strayPeaks.powerDB = reshape(values.clutter.strayPeaks.powerDB,1,[]);
values.clutter.strayPeaks.heightWidthBins = reshape(values.clutter.strayPeaks.heightWidthBins,1,[]);
values.clutter.strayPeaks.dopplerWidthBins = reshape(values.clutter.strayPeaks.dopplerWidthBins,1,[]);
values.clutter.strayPeaks.frequencyFraction = reshape(values.clutter.strayPeaks.frequencyFraction,1,[]);

cfg = Config();
cfg.schema = string(values.schema);
cfg.seed = values.seed;
cfg.rngAlgorithm = string(values.rngAlgorithm);
cfg.altitudeRange = string(values.altitudeRange);
cfg.headerOverrides = values.headerOverrides;
if strlength(string(values.observationTime)) > 0 && ...
		string(values.observationTime) ~= "NaT"
	cfg.observationTime = datetime(values.observationTime, ...
		"InputFormat","yyyy-MM-dd'T'HH:mm:ss.SSS");
end
cfg.wind = WindConfig(values.wind);
cfg.spectrum = SpectrumConfig(values.spectrum);
cfg.clutter = ClutterConfig(values.clutter);
end

function out = migrate_legacy_fields(in)
arguments
	in (1,1) struct
end
arguments (Output)
	out (1,1) struct
end
out = in;
if isfield(out,"noisePower")
	if ~isfield(out,"spectrum"), out.spectrum = struct(); end
	out.spectrum.noisePower = out.noisePower;
	out = rmfield(out,"noisePower");
end
if ~isfield(out,"clutter"), out.clutter = struct(); end

% Old configs stored Perlin settings under wind.perlin.
if isfield(out,"wind") && isfield(out.wind,"perlin")
	p = out.wind.perlin;
	map = {"meanUVW","pn_meanUVW";"amplitudeUVW","pn_amplitudeUVW"; ...
		"knotSpacingBins","pn_knotSpacingBins";"octaves","pn_octaves"};
	for k = 1:size(map,1)
		if isfield(p,map{k,1}), out.clutter.(map{k,2}) = p.(map{k,1}); end
	end
	out.wind = rmfield(out.wind,"perlin");
end

% Old configs stored bright-band and ground-clutter settings as nested structs.
if isfield(out.clutter,"brightBands")
	b = out.clutter.brightBands;
	map = {"count","bb_count";"heightBins","bb_heightBins"; ...
		"thicknessBins","bb_thicknessBins";"boostDB","bb_boostDB"};
	for k = 1:size(map,1)
		if isfield(b,map{k,1}), out.clutter.(map{k,2}) = b.(map{k,1}); end
	end
	out.clutter = rmfield(out.clutter,"brightBands");
end
if isfield(out.clutter,"ground")
	g = out.clutter.ground;
	if isfield(g,"relativePower"), out.clutter.gc_relativePower = g.relativePower; end
	if isfield(g,"sigmaBins"), out.clutter.gc_sigmaBins = g.sigmaBins; end
	out.clutter = rmfield(out.clutter,"ground");
end
if isfield(out,"brightBands")
	b = out.brightBands;
	map = {"count","bb_count";"heightBins","bb_heightBins"; ...
		"thicknessBins","bb_thicknessBins";"boostDB","bb_boostDB"};
	for k = 1:size(map,1)
		if isfield(b,map{k,1}), out.clutter.(map{k,2}) = b.(map{k,1}); end
	end
	out = rmfield(out,"brightBands");
end
if isfield(out,"strayPeaks")
	out.clutter.strayPeaks = out.strayPeaks;
	out = rmfield(out,"strayPeaks");
end

% Prior clutter schema used flat DC and ground settings.
if isfield(out.clutter,"dcRelPower") || isfield(out.clutter,"sigmaDCBins")
	if ~isfield(out.clutter,"system"), out.clutter.system = struct(); end
	if isfield(out.clutter,"dcRelPower"), out.clutter.system.relativePower = out.clutter.dcRelPower; end
	if isfield(out.clutter,"sigmaDCBins"), out.clutter.system.sigmaBins = out.clutter.sigmaDCBins; end
	if isfield(out.clutter,"dcRelPower"), out.clutter = rmfield(out.clutter,"dcRelPower"); end
	if isfield(out.clutter,"sigmaDCBins"), out.clutter = rmfield(out.clutter,"sigmaDCBins"); end
end
if isfield(out.clutter,"groundRelPower"), out.clutter.gc_relativePower = out.clutter.groundRelPower; end
if isfield(out.clutter,"sigmaGCBins"), out.clutter.gc_sigmaBins = out.clutter.sigmaGCBins; end
if isfield(out.clutter,"groundRelPower"), out.clutter = rmfield(out.clutter,"groundRelPower"); end
if isfield(out.clutter,"sigmaGCBins"), out.clutter = rmfield(out.clutter,"sigmaGCBins"); end
end

function out = merge_struct(base, override)
arguments
	base (1,1) struct
	override (1,1) struct
end
arguments (Output)
	out (1,1) struct
end
out = base;
names = fieldnames(override);
for k = 1:numel(names)
	name = names{k};
	if isfield(base,name) && isstruct(base.(name)) && isscalar(base.(name)) && ...
			isstruct(override.(name)) && isscalar(override.(name))
		out.(name) = merge_struct(base.(name),override.(name));
	else
		out.(name) = override.(name);
	end
end
end
