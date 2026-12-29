classdef SpectrumConfig < handle
	%SPECTRUMCONFIG Configures weather-spectrum shape, SNR, fades, and IQ noise.
	properties
		baseSNRdB (1,:) double = [40 -40] % Baseline SNR profile in dB; two values interpolate across height.
		sigmaV (1,:) double = [] % Optional fixed Doppler spread profile; empty derives spread from wind and turbulence.
		fadeCount (1,1) double {mustBeInteger,mustBeNonnegative} = 5
		fadeDepthDB (1,2) double = [15 45]
		fadeWidthBins (1,2) double = [2 9]
		sigmaTurbBase (1,1) double = 0.2
		sigmaChi (1,1) double = 0.2 % Spread of the correlated log-normal spectrum-width multiplier.
		addIQNoise (1,1) logical = true
		noisePower (1,1) double {mustBePositive} = 1000
	end
	methods
		function obj = SpectrumConfig(values)
			if nargin > 0, utils.assign_config_properties(obj,values); end
		end
		function values = toStruct(obj)
			values = utils.config_object_to_struct(obj);
		end
	end
end
