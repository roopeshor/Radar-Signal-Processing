classdef StrayPeakConfig < handle
	%STRAYPEAKCONFIG Configures localized off-zero Doppler interference.
	properties
		count (1,1) double {mustBeInteger,mustBeNonnegative} = 7
		powerDB (1,2) double = [10 30]
		heightWidthBins (1,2) double = [1 5]
		dopplerWidthBins (1,2) double = [1 4]
		frequencyFraction (1,2) double = [-0.9 0.9] % Doppler location as a fraction of Nyquist.
	end
	methods
		function obj = StrayPeakConfig(values)
			if nargin > 0, utils.assign_config_properties(obj,values); end
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end
