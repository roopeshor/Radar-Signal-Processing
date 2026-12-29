% PLOT_WIND_PROFILE_COMPONENTS
% MATLAB script to individually compute and plot the output of every wind synthesis
% sub-function in the +wind_synth package, as well as the total combined profile.
function [u, v, w] = get_plotted_wind_profile(cfg)
arguments
	cfg.nRangeBins
	cfg.start_height
	cfg.end_height
end
nBins = cfg.nRangeBins;
max_height = 20;
min_height = 0;
h = linspace(min_height, max_height, nBins);

u_bg = synth.atm.synoptic_bg(h);
[u_llj, v_llj] = synth.atm.somali_jet(h);
[u_tej, v_tej] = synth.atm.tropical_easterly_jet(h);
[u_qbo, v_qbo] = synth.atm.stratospheric_qbo(h);

u_mean = u_llj + u_bg + u_tej + u_qbo;
v_mean = v_llj + v_tej + v_qbo;

w_oro = synth.atm.orographic_updraft(h, u_mean);
[u_gw, v_gw, w_gw] = synth.atm.gravity_waves(h);
w_plumes = synth.atm.convective_plumes(h);
[u_turb, v_turb, w_turb] = synth.atm.kolmogorov_turbulence(h, u_mean, v_mean);

u = (u_mean + u_gw + u_turb)';
v = (v_mean + v_gw + v_turb)';
w = (w_oro + w_gw + w_plumes + w_turb)';

%% 3. Visualization - Individual Subplots for Each Component

f = figure('Position', [0, 0, 850, 1100]);
theme(f, 'light');
t = tiledlayout(3, 3, 'Padding', 'compact', 'TileSpacing', 'compact');
xlabel(t, 'velocity (m/s)');
ylabel(t, 'height (km)');

nexttile;
plot(u_bg, h, "r-");
title('Synoptic Background Profile');
legend('u_{bg}', 'Location', 'southwest');
xlim([-22, 22])

nexttile;
plot(u_llj, h, 'r'); hold on;
plot(v_llj, h,  Color="#079b47");
title('Low-Level Somali Jet');
legend('u_{sj}', 'v_{sj}', 'Location', 'southwest');
xlim([-22, 22])


nexttile;
plot(u_tej, h, 'r'); hold on;
plot(v_tej, h,  Color="#079b47");
title('Tropical Easterly Jet (TEJ)');
legend('u_{tej}', 'v_{tej}', 'Location', 'southwest');
xlim([-22, 22])

nexttile;
plot(u_qbo, h, 'r'); hold on;
plot(v_qbo, h,  Color="#079b47");
title('Stratospheric QBO Regime');
legend('u_{qbo}', 'v_{qbo}', 'Location', 'southwest');
xlim([-22, 22])

nexttile;
plot(w_oro, h, 'b'); hold on;
title('Orographic Updraft');
legend('w_{oro}', 'Location', 'southwest');
xlim([-10, 10])


nexttile;
plot(w_plumes, h, 'b');
title('Plumes');
legend('w_{plumes}', 'Location', 'southwest');
xlim([-10, 10])

nexttile;
plot(u_gw, h, 'r'); hold on;
plot(v_gw, h,  Color="#079b47");
plot(w_gw, h, 'b');
title('Gravity Wave Spectrum');
legend('u_{gw}', 'v_{gw}', 'w_{gw}', 'Location', 'southwest');
xlim([-22, 22])

nexttile;
plot(u_turb, h, 'r'); hold on;
plot(v_turb, h,  Color="#079b47");
plot(w_turb, h, 'b');
title('Kolmogorov Turbulence');
legend('\delta u', '\delta v', '\delta w', 'Location', 'southwest');
xlim([-5, 5])

nexttile;
plot(u, h, 'r'); hold on;
plot(v, h,  Color="#079b47");
plot(w, h, 'b');
title('Total Wind Profile');
legend('U_{total}', 'V_{total}', 'W_{total}', 'Location', 'southwest');
xlim([-22, 22])


ax = findobj(gcf, 'Type', 'axes');
set(ax, 'YLim', [min_height, max_height],  'XGrid', 'on', 'YGrid', 'on')

plts = findall(gcf, 'Type', 'line');
set(plts, 'LineWidth', 1.3);
end
