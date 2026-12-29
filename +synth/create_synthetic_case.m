function [obs, record] = create_synthetic_case(cfg, observationTime)
%CREATE_SYNTHETIC_CASE Generate UVW, spectra, and clutter from one saved config.
arguments (Input)
	cfg (1,1) struct = synth.default_config()
	observationTime (1,1) datetime = datetime("now")
end
arguments (Output)
	obs (1,1) Observation
	record (1,1) struct
end
% Accept hand-authored or jsondecoded configs with missing optional fields.
cfg = synth.merge_config_defaults(cfg);
stream = RandStream(cfg.rngAlgorithm,"Seed",cfg.seed);
headers = RadarData.empty(0,5);
for k = 1:5
	headerFields = cfg.headerOverrides;
	headerFields.m_sCurrentBeamCnt = k-1;
	headers(k) = synth.create_synthetic_beamheader( ...
		headerFields=headerFields,altitudeRange=cfg.altitudeRange, ...
		dateTime=observationTime);
end
n = headers(1).nRangeBins;
zStartKm = headers(1).start_height/1000;
zEndKm = headers(1).end_height/1000;
switch cfg.wind.generator
	case "physical"
		windArgs = namedargs2cell(cfg.wind.physical);
		[zKm,u,v,w] = synth.generate_wind_profile( ...
			"nRangeBins",n,"start_height",zStartKm,"end_height",zEndKm, ...
			"stream",stream,windArgs{:});
		windRecord = struct("generator","physical","profileParameters",cfg.wind.physical);
	case "perlin"
		perlinArgs = namedargs2cell(cfg.wind.perlin);
		[zKm,u,v,w,perlinRecord] = synth.generate_wind_profile_perlin( ...
			"nRangeBins",n,"start_height",zStartKm,"end_height",zEndKm, ...
			"stream",stream,perlinArgs{:});
		windRecord = perlinRecord;
	otherwise
		error("synth:UnknownWindGenerator","wind.generator must be physical or perlin.");
end
zKm = reshape(zKm,[],1);

bandEvents = create_bright_band_events(n,zKm,cfg.brightBands,stream);
bandRows = [[bandEvents.firstBin]' [bandEvents.lastBin]' [bandEvents.boostDB]'];
spacingHz = 1/(headers(1).ipp_us*1e-6*headers(1).n_coh*headers(1).nFFT);
sigmaDC = linspace(cfg.clutter.sigmaDCBins(1),cfg.clutter.sigmaDCBins(2),n).*spacingHz;
sigmaGC = linspace(cfg.clutter.sigmaGCBins(1),cfg.clutter.sigmaGCBins(2),n).*spacingHz;
baseSNR = linspace(cfg.spectrum.baseSNRdB(1),cfg.spectrum.baseSNRdB(2),n);
snrLinear = 10.^(baseSNR/10);
beamBands = struct("north",bandRows,"south",bandRows,"east",bandRows,"west",bandRows,"vertical",bandRows);
[obs, spectralRecord] = synth.create_synthetic_observation(u,v,w, ...
	headerFields=headers, SNR=snrLinear, sigma_dc=sigmaDC, sigma_gc=sigmaGC, ...
	add_iq_noise=cfg.spectrum.addIQNoise, dc_rel_power=cfg.clutter.dcRelPower, ...
	gc_rel_power=cfg.clutter.groundRelPower, bright_bands=beamBands, ...
	sigma_turb_base=cfg.spectrum.sigmaTurbBase, sigma_chi=cfg.spectrum.sigmaChi, ...
	snr_fade_count=cfg.spectrum.fadeCount, ...
	snr_fade_depth_db=cfg.spectrum.fadeDepthDB, ...
	snr_fade_width_bins=cfg.spectrum.fadeWidthBins, ...
	stray_peak_count=cfg.strayPeaks.count, ...
	stray_peak_power_db=cfg.strayPeaks.powerDB, ...
	stray_peak_height_width_bins=cfg.strayPeaks.heightWidthBins, ...
	stray_peak_doppler_width_bins=cfg.strayPeaks.dopplerWidthBins, ...
	stray_peak_frequency_fraction=cfg.strayPeaks.frequencyFraction, ...
	noise_power=cfg.noisePower, ...
	seed=cfg.seed, rng_algorithm=cfg.rngAlgorithm, stream=stream);
record = struct("schema","synth-record-1","config",cfg,"wind",windRecord, ...
	"heightKm",zKm,"u",u,"v",v,"w",w,"spectral",spectralRecord, ...
	"brightBandEvents",bandEvents, ...
	"observationDurationSeconds",numel(headers)*headers(1).nFFT* ...
		headers(1).n_coh*headers(1).in_coh*headers(1).ipp_us*1e-6, ...
	"observationTime",string(observationTime,"yyyy-MM-dd HH:mm:ss"));
end

function events = create_bright_band_events(n,zKm,cfg,stream)
arguments (Input)
	n (1,1) double {mustBeInteger,mustBePositive}
	zKm (:,1) double
	cfg (1,1) struct
	stream (1,1) RandStream
end
arguments (Output)
	events (1,:) struct
end
count = cfg.count;
if ~isempty(cfg.heightBins), count = numel(cfg.heightBins); end
template = struct("centerBin",0,"centerHeightKm",0,"firstBin",0, ...
	"lastBin",0,"thicknessBins",0,"boostDB",0);
events = repmat(template,1,count);
for k = 1:count
	if isempty(cfg.heightBins), center = randi(stream,n);
	else, center = min(n,max(1,round(cfg.heightBins(k)))); end
	thickness = max(1,round(sample_range(stream,cfg.thicknessBins)));
	first = max(1,center-floor((thickness-1)/2));
	last = min(n,first+thickness-1);
	first = max(1,last-thickness+1);
	events(k) = struct("centerBin",center,"centerHeightKm",zKm(center), ...
		"firstBin",first,"lastBin",last,"thicknessBins",last-first+1, ...
		"boostDB",sample_range(stream,cfg.boostDB));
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
value = limits(1)+rand(stream)*(limits(2)-limits(1));
end
