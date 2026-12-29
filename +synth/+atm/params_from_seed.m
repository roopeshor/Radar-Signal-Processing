function cfg = params_from_seed(seed)
% Create a randomized atmospheric parameter generator config.
arguments (Input)
	seed (1,1) double {mustBeInteger,mustBeNonnegative}
end
arguments (Output)
	cfg (1,1) Config
end
cfg = synth.default_config();

rngS = RandStream("mt19937ar","Seed",seed);
alts = ["lower","middle","upper"];
p = cfg.wind.physical;

cfg.seed = seed;
cfg.altitudeRange = alts(randi(rngS,numel(alts)));

p.kt_tlpeak     = 10 + 5*rand(rngS);
p.kt_vaf        = 0.1 + rand(rngS)/5;
p.kt_bf         = 1 + 5*rand(rngS);
p.kt_maxT       = 0.5 + 2*rand(rngS);
p.sj_center     = 1 + 2*rand(rngS);
p.sj_uv         = (rand(rngS)-0.5)*10;
p.tej_u         = (rand(rngS)-0.5)*30;
p.tej_v         = (rand(rngS)-0.5)*30;
p.tej_alt       = 2 + 10*rand(rngS);
p.qbo_lambda    = 5 + 10*rand(rngS);
p.qbo_u         = (rand(rngS)-0.5)*20;
p.qbo_v         = (rand(rngS)-0.5)*20;
p.gw_nmodes     = randi(rngS,[5 25]);
p.gw_amp        = 1 + 2*rand(rngS);
p.plume_count   = randi(rngS,[1 6]);
p.plume_max_alt = 5 + 3*rand(rngS);
p.bg_z0_m       = (0.5+rand(rngS))/100;
p.gw_damp_scale = 1 + 10*rand(rngS);
p.qbo_alt       = 5 + 10*rand(rngS);
p.bg_blh        = 1 + rand(rngS);

cfg.wind.physical = p;

cfg.clutter.bb_count = randi(rngS,[1 4]);
cfg.clutter.strayPeaks.count = randi(rngS,[3 12]);
cfg.spectrum.fadeCount = randi(rngS,[3 9]);
end
