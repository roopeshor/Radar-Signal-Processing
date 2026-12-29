function [obj, metadata] = create_synthetic_observation(u, v, w, headers, spectrumCfg, clutterCfg, stream)
%CREATE_SYNTHETIC_OBSERVATION Synthesize all beams from grouped configuration.
arguments (Input)
	u (1,:) double
	v (1,:) double
	w (1,:) double
	headers (1,5) RadarData
	spectrumCfg (1,1) SpectrumConfig
	clutterCfg (1,1) ClutterConfig
	stream (1,1) RandStream
end
arguments (Output)
	obj (1,1) Observation
	metadata (1,1) struct
end
H0 = headers(1);
nRangeBins = H0.nRangeBins;
rangeResolution = 3e8 * H0.m_fBaudLength_us * 1e-6 / 2;
heightM = H0.m_fWindow1StartHeight + (0:nRangeBins-1)' * rangeResolution;
[snrProfile,snrProfileDB,snrFades] = synth.make_snr_profile( ...
	nRangeBins,spectrumCfg,stream);
strayEvents = synth.clutter.make_stray_peak_pts( ...
	clutterCfg.strayPeaks,nRangeBins,H0.nFFT,stream);
bandEvents = make_bright_band_events(nRangeBins,heightM/1000,clutterCfg,stream);
bandRows = zeros(numel(bandEvents),3);
if ~isempty(bandEvents)
	bandRows = [[bandEvents.firstBin]' [bandEvents.lastBin]' [bandEvents.boostDB]'];
end
frequencySpacing = 1/(H0.ipp_us*1e-6*H0.n_coh*H0.nFFT);
sigmaDC = linspace(clutterCfg.system.sigmaBins(1), ...
	clutterCfg.system.sigmaBins(2),nRangeBins) .* frequencySpacing;
sigmaGC = linspace(clutterCfg.gc_sigmaBins(1), ...
	clutterCfg.gc_sigmaBins(2),nRangeBins) .* frequencySpacing;

bandByBeam = struct("north",bandRows,"south",bandRows,"east",bandRows, ...
	"west",bandRows,"vertical",bandRows);
for k = 1:5
	H = headers(k);
	vr = utils.compute_radial_velocity(u,v,w,H.m_fAzimuth,H.m_fOffZenith);
	if ~isempty(spectrumCfg.sigmaV)
		specW = spectrumCfg.sigmaV;
	else
		specW = synth.compute_spectrum_spread(heightM'/1000,u,v,w,vr, ...
			spectrumCfg,stream);
	end
	H.ref_M1 = -vr / (3e8/205e6/2);
	beamConfig = struct("vr",vr,"header",H,"specW",specW, ...
		"snr",snrProfile,"brightBands",bandByBeam.(H.direction), ...
		"strayPeaks",strayEvents,"sigmaDC",sigmaDC,"sigmaGC",sigmaGC);
	H.BeamData = synth.synthesize_iq_data(beamConfig,spectrumCfg,clutterCfg,stream);
	headers(k) = H;
end
obj = utils.get_observation(headers);
obj.ref_height = heightM;
obj.ref_U = u;
obj.ref_V = v;
obj.ref_W = w;
metadata = struct("height",heightM,"u",u,"v",v,"w",w, ...
	"snrDB",snrProfileDB,"snrFades",snrFades,"strayPeaks",strayEvents, ...
	"brightBands",bandEvents);
end

function events = make_bright_band_events(n,zKm,cfg,stream)
arguments
	n (1,1) double {mustBeInteger,mustBePositive}
	zKm (:,1) double
	cfg (1,1) ClutterConfig
	stream (1,1) RandStream
end
template = struct("centerBin",0,"centerHeightKm",0,"firstBin",0, ...
	"lastBin",0,"thicknessBins",0,"boostDB",0);
count = cfg.bb_count;
if ~isempty(cfg.bb_heightBins), count = numel(cfg.bb_heightBins); end
events = repmat(template,1,count);
for k = 1:count
	if isempty(cfg.bb_heightBins), center = randi(stream,n);
	else, center = min(n,max(1,round(cfg.bb_heightBins(k)))); end
	thickness = max(1,round(sample_range(stream,cfg.bb_thicknessBins)));
	first = max(1,center-floor((thickness-1)/2));
	last = min(n,first+thickness-1);
	first = max(1,last-thickness+1);
	events(k) = struct("centerBin",center,"centerHeightKm",zKm(center), ...
		"firstBin",first,"lastBin",last,"thicknessBins",last-first+1, ...
		"boostDB",sample_range(stream,cfg.bb_boostDB));
end
end

function value = sample_range(stream,limits)
arguments
	stream (1,1) RandStream
	limits (1,2) double
end
value = limits(1)+rand(stream)*(limits(2)-limits(1));
end
