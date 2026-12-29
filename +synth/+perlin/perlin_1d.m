function noise = perlin_1d(n, knotSpacing, stream)
%PERLIN_NOISE_1D One-dimensional gradient Perlin noise, normalized to unit std.
arguments (Input)
	n (1,1) double {mustBeInteger,mustBePositive}
	knotSpacing (1,1) double {mustBePositive}
	stream (1,1) RandStream = RandStream.getGlobalStream
end
arguments (Output)
	noise (1,:) double
end
x = 0:n-1;
cellIndex = floor(x ./ knotSpacing);
t = (x ./ knotSpacing) - cellIndex;
gradient = 2*rand(stream,1,max(cellIndex)+2)-1;
left = gradient(cellIndex+1).*t;
right = gradient(cellIndex+2).*(t-1);
fade = t.^3.*(t.*(t*6-15)+10);
noise = (1-fade).*left + fade.*right;
noise = noise ./ max(std(noise),eps);
end
