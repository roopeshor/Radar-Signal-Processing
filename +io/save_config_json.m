function save_config_json(cfg, filepath)
%IO.SAVE_CONFIG_JSON Save a synth configuration readable by io.load_config_json.
arguments
	cfg (1,1) struct
	filepath (1,1) string
end
io.write_json(cfg,filepath);
end
