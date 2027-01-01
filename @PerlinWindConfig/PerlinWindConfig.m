classdef PerlinWindConfig < handle
	% Parameters for the 1-D Perlin UVW profile generator.
	properties
		meanUVW (1,3) double = [0 0 0]
		amplitudeUVW (1,3) double = [8 7 1.5]
		knotSpacingBins (1,3) double = [22 30 16]
		octaves (1,1) double {mustBeInteger,mustBePositive} = 3
	end
	methods
		function obj = PerlinWindConfig(values)
			if nargin > 0, utils.assign_config_properties(obj,values); end
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end
