function cfg = randomize_config(seed)
%RANDOMIZE_CONFIG Create a randomized but fully recorded seeded benchmark config.
arguments
	seed (1,1) double {mustBeInteger,mustBeNonnegative}
end
arguments (Output)
	cfg (1,1) struct
end
cfg = synth.default_config();
cfg.seed = seed;
rngStream = RandStream("mt19937ar","Seed",seed);
alts = ["lower","middle","upper"];
cfg.altitudeRange = alts(randi(rngStream,numel(alts)));
p = cfg.wind.physical;
p.kt_tlpeak = 10 + 5*rand(rngStream);
p.kt_vaf = 0.1 + rand(rngStream)/5;
p.kt_bf = 1 + 5*rand(rngStream);
p.kt_maxT = 0.5 + 2*rand(rngStream);
p.sj_center = 1 + 2*rand(rngStream);
p.sj_uv = (rand(rngStream)-0.5)*10;
p.tej_u = (rand(rngStream)-0.5)*30;
p.tej_v = (rand(rngStream)-0.5)*30;
p.tej_alt = 2 + 10*rand(rngStream);
p.qbo_lambda = 5 + 10*rand(rngStream);
p.qbo_u = (rand(rngStream)-0.5)*20;
p.qbo_v = (rand(rngStream)-0.5)*20;
p.gw_nmodes = randi(rngStream,[5 25]);
p.gw_amp = 1 + 2*rand(rngStream);
p.plume_count = randi(rngStream,[1 6]);
p.plume_max_alt = 5 + 3*rand(rngStream);
p.bg_z0_m = (0.5+rand(rngStream))/100;
p.gw_damp_scale = 1 + 10*rand(rngStream);
p.qbo_alt = 5 + 10*rand(rngStream);
p.bg_blh = 1 + rand(rngStream);
cfg.wind.physical = p;
cfg.brightBands.count = randi(rngStream,[1 4]);
cfg.strayPeaks.count = randi(rngStream,[3 12]);
cfg.spectrum.fadeCount = randi(rngStream,[3 9]);
end
