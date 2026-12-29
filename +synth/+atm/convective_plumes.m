function w_plumes = convective_plumes(h, atmConfig, stream)
arguments (Input)
	h (1, :) double
	atmConfig (1,1) PhysicalWindConfig
	stream (1,1) RandStream
end
arguments (Output)
	w_plumes (1, :) double
end
% Random Convective Plumes in Lower Troposphere
z = h(:);
N = length(z);
w_plumes_col = zeros(N, 1);
for p = 1:atmConfig.plume_count
	z_center = 0.8 + rand(stream) * (atmConfig.plume_max_alt - 0.8);
	w_peak = (rand(stream) - 0.3) * 2.5;
	w_width = 0.2 + rand(stream) * 0.4;
	w_plumes_col = w_plumes_col + w_peak * exp(-((z - z_center)/w_width).^2);
end
w_plumes = w_plumes_col';
end
