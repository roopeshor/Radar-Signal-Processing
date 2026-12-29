function [z, u, v, w] = generate_wind_profile(atmConfig, nRangeBins, startHeightKm, endHeightKm, stream)
arguments (Input)
	atmConfig (1,1) PhysicalWindConfig
	nRangeBins (1,1) double {mustBeInteger,mustBePositive}
	startHeightKm (1,1) double
	endHeightKm (1,1) double
	stream (1,1) RandStream
end
arguments (Output)
	z (:, 1) double
	u (1, :) double
	v (1, :) double
	w (1, :) double
end

% Height grid configuration (km)
h = linspace(startHeightKm, endHeightKm, nRangeBins);
N = length(h);

%% Synoptic Background Profile
u_bg = synth.atm.synoptic_bg(h,atmConfig);

%% Low-Level Somali Jet
[u_llj,v_llj] = synth.atm.somali_jet(h,atmConfig);

%% Tropical Easterly Jet
[u_tej,v_tej] = synth.atm.tropical_easterly_jet(h,atmConfig);

%% Stratospheric QBO Regime
[u_qbo,v_qbo] = synth.atm.stratospheric_qbo(h,atmConfig);

%%horizontal components with Spatial Jitter
u_mean = u_llj + u_bg + u_tej + u_qbo;
v_mean = v_llj + v_tej + v_qbo;

jitter_u = atmConfig.jitter_amp * (smoothdata(randn(stream, N, 1), 'gaussian', 30))';
jitter_v = atmConfig.jitter_amp * (smoothdata(randn(stream, N, 1), 'gaussian', 30))';
u_mean = u_mean + jitter_u;
v_mean = v_mean + jitter_v;

%% Orographic Updraft
w_oro = synth.atm.orographic_updraft(h,u_mean,atmConfig);

%% Continuous Gravity Wave Spectrum
[u_gw,v_gw,w_gw] = synth.atm.gravity_waves(h,atmConfig,stream);

%% Random Convective Plumes in Lower Troposphere
w_plumes = synth.atm.convective_plumes(h,atmConfig,stream);

%% Stable Kolmogorov Turbulence with Log-Normal Intermittency
[u_turb,v_turb,w_turb] = synth.atm.kolmogorov_turbulence( ...
	h,u_mean,v_mean,atmConfig,stream);

%%3D Wind Vector Assembly
z = h';
u = (u_mean + u_gw + u_turb)';
v = (v_mean + v_gw + v_turb)';
w = (w_oro + w_gw + w_plumes + w_turb)';
end
