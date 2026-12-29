%RUN_BENCHMARK Synthesize cases, run estimator pipelines, and optionally export raw files.
% Example: run_benchmark("runs/tester",1:2,false,false,true)
% Raw files are written as <output_folder>/raw/<exp_file>.raw when EXPORT_RAW is true.
function run_benchmark(folder_name, exp_arr, SAVE_DATA, SAVE_PLOTS, EXPORT_RAW, START_TIME)
arguments
	folder_name (1,1) string = "runs/sim"
	exp_arr {mustBeA(exp_arr,["double", "string"]),mustBeVector} = 1:2
	SAVE_DATA (1,1) logical = true
	SAVE_PLOTS (1,1) logical = true
	EXPORT_RAW (1,1) logical = true
	START_TIME (1,1) datetime = datetime("now")
end

%%%%% IO opers
plts_folder = fullfile(folder_name, "plots");
if ~isfolder(folder_name)
	mkdir(folder_name);
end

if ~isfolder(plts_folder)
	mkdir(plts_folder);
end
raw_folder = fullfile(folder_name,"raw");
if EXPORT_RAW && ~isfolder(raw_folder)
	mkdir(raw_folder);
end

params_file = fopen(fullfile(folder_name, "params.json"), 'at');
MSE_file    = fopen(fullfile(folder_name, "MSE.tsv"), 'at');
corr_file   = fopen(fullfile(folder_name, "corr.tsv"), 'at');
exectime_file  = fopen(fullfile(folder_name, "exec_time.tsv"), 'at');

if params_file == -1 || MSE_file == -1 || exectime_file == -1 || corr_file == -1
	error('Output file could not be opened.');
end

if SAVE_DATA
	fprintf(exectime_file,"exp_id\tmethod\ttime(ms)\n");
	fprintf(MSE_file,  "exp_id\tmethod\tdirection\tMSE\n");
	fprintf(corr_file, "exp_id\tmethod\tdirection\tCorrelation\n");
end

fs_handle = struct(...
	"bench", exectime_file, ...
	"MSE", MSE_file, ...
	"corr_file", corr_file, ...
	"save_data", SAVE_DATA, ...
	"save_plots", SAVE_PLOTS ...
);


%%%%%%%%% Iter loop
observation_time = START_TIME;
for exp_idx=1:numel(exp_arr)
	exp_file = exp_arr(exp_idx);

	disp("============== Exp: " + exp_file + " ==============")

	[obs_base, params] = gen_rand_data(exp_idx,observation_time);
	if EXPORT_RAW
		rawHeaders = [obs_base.vertical,obs_base.west,obs_base.east, ...
			obs_base.south,obs_base.north];
		rawName = string(exp_file);
		[~,rawStem,rawExtension] = fileparts(rawName);
		if rawStem == "", rawStem = rawName; end
		if lower(rawExtension) ~= ".raw"
			rawStem = rawStem + rawExtension;
			rawExtension = ".raw";
		end
		rawPath = fullfile(raw_folder,rawStem+rawExtension);
		io.write_raw_file(rawHeaders,rawPath);
		fprintf("Exported raw file: %s\n",rawPath);
	end
	% One profile contains NFFT samples, each formed from nCoh pulses at the IPP.
	% Repeat for nInCoh and all five DBS beams to get the full observation dwell.
	cycle_seconds = 5 * obs_base.nFFT * obs_base.n_coh * obs_base.in_coh * obs_base.ipp_us * 1e-6;
	observation_time = observation_time + seconds(cycle_seconds);
	stringified_param = jsonencode(params);
	if SAVE_DATA
		fprintf(params_file,"%d: %s\n", exp_idx, stringified_param);
	end

	%%%%%% ime %%%%%%%
	obs_ime = obs_base;
	tic;
	obs_ime = utils.apply_beam_fx(obs_ime, @ime.compute_beam_spectra);
	obs_ime = utils.apply_beam_fx(obs_ime, @ime.denoise_beam);
	obs_ime = utils.apply_beam_fx(obs_ime, @ime.estimate_params, vel_axis=obs_ime.velocities);
	elapsed = toc;
	beam_valid_bin_masks = struct(...
		"north", ~isnan(obs_ime.north.M1), ...
		"east", ~isnan(obs_ime.east.M1), ...
		"west", ~isnan(obs_ime.west.M1), ...
		"south", ~isnan(obs_ime.south.M1), ...
		"vertical", ~isnan(obs_ime.vertical.M1) ...
		);
	plot_results(obs_ime, "ime", exp_idx, params, elapsed, beam_valid_bin_masks);
	clear obs_ime;

	%%%%%% mccf %%%%%%%
	obs_mccf = obs_base;
	tic;
	obs_mccf = utils.apply_beam_fx(obs_mccf, @mccf.compute_all_params, wind_shear=1, win_coeff=2);
	elapsed = toc;
	plot_results(obs_mccf, "mccf", exp_idx, params, elapsed, beam_valid_bin_masks);


	%%%%%% simple %%%%%%%
	obs_simp = obs_base;
	tic;
	obs_simp = utils.apply_beam_fx(obs_simp, @simple.compute_beam_spectra);
	obs_simp = utils.apply_beam_fx(obs_simp, @simple.denoise_beam);
	obs_simp = utils.apply_beam_fx(obs_simp, @simple.compute_moments);
	elapsed = toc;
	plot_results(obs_simp, "simple", exp_idx, params, elapsed, beam_valid_bin_masks);
	clear obs_simp;

	%%%%%% MC+ime denoiser+ime moment estimator %%%%%%%
	obs_hyb = obs_base;
	tic;
	obs_hyb = utils.apply_beam_fx(obs_hyb, @mccf.compute_beam_spectra);
	obs_hyb = utils.apply_beam_fx(obs_hyb, @ime.denoise_beam);
	obs_hyb = utils.apply_beam_fx(obs_hyb, @ime.estimate_params, vel_axis=obs_hyb.velocities);
	elapsed = toc;
	plot_results(obs_hyb, "mc+den+ime", exp_idx, params, elapsed, beam_valid_bin_masks);
	clear obs_hyb;

	%%%%%% MC+ime moment estimator %%%%%%%
	obs_hyb2 = obs_base;
	tic;
	obs_hyb2 = utils.apply_beam_fx(obs_hyb2, @mccf.compute_beam_spectra);
	obs_hyb2 = utils.apply_beam_fx(obs_hyb2, @ime.estimate_params, vel_axis=obs_hyb2.velocities);
	elapsed = toc;
	plot_results(obs_hyb2, "mc+ime", exp_idx, params, elapsed, beam_valid_bin_masks);

	clear params obs_* ;
	close all;
end
	function plot_results(obs, method_name, exp_idx, params, t, beamMasks)
		if fs_handle.save_data
			fprintf(fs_handle.bench, "%d\t%s\t%f\n", exp_idx, method_name, t);
		end
		for idx = 1:5
			try
				beam_dir = Data.directions(idx);
				alt_mask = beamMasks.(beam_dir);
				beam = obs.(beam_dir);
				M = beam.M1(alt_mask);
				ref = beam.ref_M1(alt_mask) * obs.DBS_Factor;

				params.mse = immse(ref, M);
				R = corrcoef(ref, M);
				params.corr = R(1, 2);

				if fs_handle.save_data
					fprintf(fs_handle.MSE, "%d\t%s\t%s\t%f\n", exp_idx, method_name, beam_dir, params.mse);
					fprintf(fs_handle.corr_file, "%d\t%s\t%s\t%f\n", exp_idx, method_name, beam_dir, params.corr);
				end

				if fs_handle.save_plots
					plt_file = fullfile(plts_folder, exp_idx + "_"+method_name+"_" + idx + ".png");
					if ~exist(plt_file, 'file')
						f = figure('Visible', 'off', 'Units', "pixels", 'Position', [0, 0, 800, 1100]);
						theme(f, 'light');
						data = 20*log10(abs(beam.spectra));
						plt.plot_doppler_spectra(...
							spectra   = data, ...
							direction = beam.direction, ...
							ref_m     = -beam.ref_M1 * obs.DBS_Factor, ...
							comp_m    = -beam.M1 * obs.DBS_Factor, ...
							heights   = obs.heights/1000, ...
							x_max     = obs.v_max ...
							);
						colorbar
						clim([-150,0]);
						set(groot, 'defaultAxesFontSize', 20)
						stringified_param = jsonencode(params);
						imwrite(getframe(f).cdata, plt_file, ...
							'Comment', stringified_param ...
							);
						close(f)
					end
				end
			catch err
				warning("failed to process " + beam_dir +  " using "+ method_name + ":");
				warning(err.message);
			end
		end
	end
end

function [obs_base, params] = gen_rand_data(seed, observationTime)
arguments (Input)
	seed (1,1) double {mustBeInteger,mustBeNonnegative}
	observationTime (1,1) datetime
end
arguments (Output)
	obs_base (1,1) Observation
	params (1,1) struct
end
cfg = synth.atm.params_from_seed(seed);
[obs_base, params] = synth.create_synthetic_case(cfg,observationTime);
end

% files = dir("Data/Mode_2/*.raw");
% fulfiles = fullfile(string({files.folder}), string({files.name}))';
