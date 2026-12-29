function value = randr(stream, limits)
% creates a random number within given limits and random stream
arguments (Input)
	stream (1, 1) RandStream
	limits (1, 2) double
end
arguments (Output)
	value (1, 1) double
end
value = limits(1) + rand(stream)*(limits(2)-limits(1));
end
