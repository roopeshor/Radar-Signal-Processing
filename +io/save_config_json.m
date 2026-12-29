function save_config_json(cfg, filepath)
%IO.SAVE_CONFIG_JSON Save a synth configuration readable by io.load_config_json.
arguments
	cfg
	filepath (1,1) string
end
if isobject(cfg) && ismethod(cfg,"toStruct"), cfg = cfg.toStruct(); end
if ~isstruct(cfg) || ~isscalar(cfg)
	error("io:InvalidConfig","Config must be a Config object or scalar struct.");
end
io.write_json(cfg,filepath);
end
