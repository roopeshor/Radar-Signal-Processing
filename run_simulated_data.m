% Synthesizes raw ST Radar data from randomly generated data
% and runs all variations of pipelines
function run_simulated_data()
SAVE_PLOTS = true;
fs_handle = struct("write_file", false);
plts_folder = fullfile("simulated_run", "resim", "plots");

if ~isfolder(plts_folder)
	mkdir(plts_folder)
end
exp_idx = 1000;
cfg = synth.atm.params_from_seed(exp_idx);
cfg.altitudeRange = "lower";
cfg.clutter.gc_relativePower = 0.0036870949190243346;
bandRows = [[8,5];[9,5];[10,9.4089300193476];[11,5]; ...
	[50,5];[51,6.2067438260920014];[52,7.3565632970496884]; ...
	[53,14.232862187896071];[95,5];[96,5];[97,5];[98,5]; ...
	[134,5];[135,5];[136,5];[137,17.545456908090912]];
cfg.clutter.bb_heightBins = bandRows(:,1)';
cfg.clutter.bb_count = size(bandRows,1);
cfg.clutter.bb_boostDB = [min(bandRows(:,2)),max(bandRows(:,2))];
cfg.spectrum.baseSNRdB = [50,-35];
params = cfg.toStruct();
headers = RadarData.empty(0,5);
observationTime = datetime("now");
for i=1:5
	headers(i) = synth.create_synthetic_beamheader( ...
		headerFields=struct("m_sCurrentBeamCnt",i-1), ...
		altitudeRange=cfg.altitudeRange,dateTime=observationTime);
end
nRangeBins = headers(1).nRangeBins;
stream = RandStream(cfg.rngAlgorithm,"Seed",cfg.seed);
[z,u,v,w] = synth.generate_wind_profile(cfg.wind.physical,nRangeBins, ...
	headers(1).start_height/1000,headers(1).end_height/1000,stream);
w = zeros(size(w));
obs = synth.create_synthetic_observation( ...
	u,v,w,headers,cfg.spectrum,cfg.clutter,stream);

disp("running mccf")
obs = utils.apply_beam_fx(obs, @mccf.compute_all_params, wind_shear=1, win_coeff=2);

for idx = 1:5
	beam_dir = Data.directions(idx);
	beam = obs.(beam_dir);
	M = beam.M1;
	ref = beam.ref_M1 * obs.DBS_Factor;

	params.mse = immse(ref, M);
	R = corrcoef(ref, M);
	params.corr = R(1, 2);

	if fs_handle.write_file
		fprintf(fs_handle.MSE, "%d\t%s\t%s\t%f\n", exp_idx, "mccf", beam_dir, params.mse);
		fprintf(fs_handle.corr_file, "%d\t%s\t%s\t%f\n", exp_idx, "mccf", beam_dir, params.corr);
	end

	if SAVE_PLOTS
		f = figure('Visible', 'off', 'Units', "pixels", 'Position', [0, 0, 800, 1100], 'Color', "white");
		theme(f, 'light');
		data = 20*log10(abs(beam.spectra));
		plt.plot_doppler_spectra(...
			spectra   = data,                           ...
			direction = beam.direction,                 ...
			ref_m     = -beam.ref_M1 * obs.DBS_Factor, ...
			comp_m    = -beam.M1 * obs.DBS_Factor,                             ...
			heights   = obs.heights/1000,              ...
			x_max     = obs.v_max          ...
			)
		colorbar
		clim([-150,0]);
		set(groot, 'defaultAxesFontSize', 20)
		plt_file = fullfile(plts_folder, exp_idx + "_"+"mccf"+"_" + beam_dir + ".png");
		imwrite(getframe(f).cdata, plt_file, ...
			'Comment', jsonencode(params) ...
			);
		f = figure('Visible', 'off', 'Units', "pixels", 'Position', [0, 0, 800, 1100], 'Color', "white");
		theme(f, 'light');
		data = 20*log10(abs(beam.spectra));
		plt.plot_doppler_spectra(...
			spectra   = data,                           ...
			direction = beam.direction,                 ...
			heights   = obs.heights/1000,              ...
			x_max     = obs.v_max          ...
			)
		colorbar
		clim([-150,0]);
		set(groot, 'defaultAxesFontSize', 20)
		plt_file = fullfile(plts_folder, "raw_"+exp_idx + "_"+"mccf"+"_" + beam_dir + ".png");
		imwrite(getframe(f).cdata, plt_file, ...
			'Comment', jsonencode(params) ...
			);
		% close(f)
	end
end
end
