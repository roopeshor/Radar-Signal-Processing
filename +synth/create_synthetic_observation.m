function [obj, metadata] = create_synthetic_observation(u, v, w, cfg)
% synth.create_synthetic_observation Synthesizes an Observation object with ground-truth wind profiles.
%
%   Generates 5-beam IQ data cubes via Zrnic spectral simulation, sets reference moments and wind vector
%   profiles (u, v, w), and optionally writes out a .raw binary data file.

arguments (Input)
	% Zonal wind profile vector (m/s).
	u (1, :) double
	% Meridional wind profile vector (m/s).
	v (1, :) double
	% Vertical wind profile vector (m/s).
	w (1, :) double
	% Custom header property overrides.
	cfg.headerFields (1, 5) RadarData
	% Destination filepath to save synthetic .raw binary file.
	cfg.filepath (1,1) string = ""

	% spectrum broadening
	cfg.sigma_v {mustBeA(cfg.sigma_v,["double","string"]),mustBeVector} = ""
	% SNR array across range bins.
	cfg.SNR (1, :) double = []
	% width of DC component across range bins.
	cfg.sigma_dc (1, :) double = []
	cfg.sigma_gc (1, :) double = []
	% Flag to add complex Gaussian noise to IQ series.
	cfg.add_iq_noise (1,1) logical = true
	% additional dc offset. this fraction of peak value of spectrum is added to signal in time domain
	cfg.dc_rel_power (1,1) double = 0
	% ground clutter power. this fraction of peak value of spectrum is added to signal in time domain
	cfg.gc_rel_power (1,1) double = 0.005
	% Per-beam [range bin, boost dB] or [first bin, last bin, boost dB] rows
	cfg.bright_bands struct = struct([])
	cfg.sigma_turb_base (1, 1) double = 0
	cfg.sigma_chi (1, 1) double = 0.1
	cfg.seed (1,1) double = 1
	cfg.rng_algorithm string = "mt19937ar"
	cfg.stream {mustBeStreamOrEmpty} = []
	cfg.snr_fade_count (1,1) double {mustBeInteger,mustBeNonnegative} = 5
	cfg.snr_fade_depth_db (1,2) double = [15 45]
	cfg.snr_fade_width_bins (1,2) double = [2 9]
	cfg.stray_peak_count (1,1) double {mustBeInteger,mustBeNonnegative} = 0
	cfg.stray_peak_power_db (1,2) double = [10 30]
	cfg.stray_peak_height_width_bins (1,2) double = [1 5]
	cfg.stray_peak_doppler_width_bins (1,2) double = [1 4]
	cfg.stray_peak_frequency_fraction (1,2) double = [-0.9 0.9]
	cfg.noise_power (1,1) double {mustBePositive} = 1000
end
arguments (Output)
	% Synthesized Observation object populated with 5 beams and reference profiles.
	obj Observation
	metadata (1,1) struct
end

Headers = cfg.headerFields;
H = cfg.headerFields(1);
if isempty(cfg.stream)
	stream = RandStream(cfg.rng_algorithm, "Seed", cfg.seed);
else
	stream = cfg.stream;
end
range_res = 3e8 * (H.m_fBaudLength_us * 1e-6) / 2;
z = H.m_fWindow1StartHeight + (0:H.m_sNumOfRangeBins-1)' * range_res;

DBS_V = 3.0e8 / 205e6 / 2.0;
if isempty(cfg.SNR)
	base_snr_db = linspace(40,-40,H.nRangeBins);
else
	base_snr_db = 10*log10(max(cfg.SNR,realmin));
end
[snr_profile,snr_profile_db,fade_events] = synth.generate_snr_profile( ...
	H.nRangeBins,base_snr_db,stream,fadeCount=cfg.snr_fade_count, ...
	fadeDepthDB=cfg.snr_fade_depth_db,fadeWidthBins=cfg.snr_fade_width_bins);
stray_events = synth.generate_stray_peaks(H.nRangeBins,H.nFFT,stream, ...
	count=cfg.stray_peak_count,powerDB=cfg.stray_peak_power_db, ...
	heightWidthBins=cfg.stray_peak_height_width_bins, ...
	dopplerWidthBins=cfg.stray_peak_doppler_width_bins, ...
	frequencyFraction=cfg.stray_peak_frequency_fraction);
band_events = struct();

for k = 1:5
	H = Headers(k);
	vr = utils.compute_radial_velocity(u, v, w, H.m_fAzimuth, H.m_fOffZenith);
	sv = cfg.sigma_v;
	if (class(sv) == "string")
		sv = synth.compute_spectrum_broadening(z, u, v, w, vr, ...
			cfg.sigma_turb_base,cfg.sigma_chi,stream);
	end
	Headers(k).ref_M1 = - vr / DBS_V;
	bb = [];
	if (isfield(cfg.bright_bands, Headers(k).direction))
		bb = cfg.bright_bands.(Headers(k).direction);
	end
	if isempty(bb), bb = zeros(0,2); end
	band_events.(Headers(k).direction) = bb;
	Headers(k).BeamData = synth.synthesize_iq_data(...
		vr           = vr,              ...
		Header       = H,               ...
		spec_w       = sv,      ...
		SNR          = snr_profile,       ...
		add_iq_noise = cfg.add_iq_noise, ...
		dc_rel_power = cfg.dc_rel_power, ...
		gc_rel_power = cfg.gc_rel_power, ...
		sigma_dc     = cfg.sigma_dc, ...
		sigma_gc     = cfg.sigma_gc, ...
		bright_bands = bb, ...
		stray_peaks  = stray_events, ...
		noise_power  = cfg.noise_power, ...
		stream       = stream ...
		);
end
if cfg.filepath ~= ""; io.write_raw_file(Headers, cfg.filepath); end
obj = utils.get_observation(Headers);

obj.ref_height = z;
obj.ref_U = u;
obj.ref_V = v;
obj.ref_W = w;
metadata = struct("seed",cfg.seed,"height",z,"u",u,"v",v,"w",w, ...
	"snrDB",snr_profile_db,"snrFades",fade_events,"strayPeaks",stray_events, ...
	"brightBands",band_events);

end

function mustBeStreamOrEmpty(value)
arguments
	value {mustBeA(value,["RandStream","double"])}
end
if ~isempty(value) && ~isa(value,"RandStream")
	error("synth:InvalidStream","stream must be a RandStream or empty.");
end
end
