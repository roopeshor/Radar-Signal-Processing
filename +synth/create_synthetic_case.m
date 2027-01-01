function [obs, record] = create_synthetic_case(cfg, observationTime)
%CREATE_SYNTHETIC_CASE Generate and record a complete reproducible case.
arguments (Input)
	cfg (1,1) Config = synth.default_config()
	observationTime (1,1) datetime = NaT
end
arguments (Output)
	obs (1,1) Observation
	record (1,1) struct
end
cfg = utils.create_synth_cfg(cfg);
if isnat(observationTime)
	if isnat(cfg.observationTime), cfg.observationTime = datetime("now"); end
else
	cfg.observationTime = observationTime;
end
stream = RandStream(cfg.rngAlgorithm,"Seed",cfg.seed);

headers = RadarData.empty(0,5);
for k = 1:5
	headerFields = cfg.headerOverrides;
	headerFields.m_sCurrentBeamCnt = k-1;
	headers(k) = synth.create_synthetic_beamheader( ...
		headerFields=headerFields,altitudeRange=cfg.altitudeRange, ...
		dateTime=cfg.observationTime);
end
n = headers(1).nRangeBins;
zStartKm = headers(1).start_height/1000;
zEndKm = headers(1).end_height/1000;
switch cfg.wind.generator
	case "physical"
		[zKm,u,v,w] = synth.generate_wind_profile( ...
			cfg.wind.physical,n,zStartKm,zEndKm,stream);
		windRecord = struct("generator","physical", ...
			"profileParameters",cfg.wind.physical.toStruct());
	case "perlin"
		[zKm,u,v,w,windRecord] = synth.generate_wind_profile_perlin( ...
			cfg.wind.perlin,n,zStartKm,zEndKm,stream);
	otherwise
		error("synth:UnknownWindGenerator", ...
			"wind.generator must be physical or perlin.");
end

zKm = reshape(zKm,[],1);
[obs,spectralRecord] = synth.create_synthetic_observation( ...
	u,v,w,headers,cfg.spectrum,cfg.clutter,stream);
record = struct( ...
	"schema","synth-record-2", ...
	"config",cfg.toStruct(), ...
	"wind",windRecord, ...
	"heightKm",zKm,"u",u,"v",v,"w",w, ...
	"spectral",spectralRecord, ...
	"observationDurationSeconds",numel(headers)*headers(1).nFFT* ...
		headers(1).n_coh*headers(1).in_coh*headers(1).ipp_us*1e-6, ...
	"observationTime",string(cfg.observationTime,"yyyy-MM-dd HH:mm:ss"));
end
