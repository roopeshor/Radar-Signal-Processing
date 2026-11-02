function sonde = read_radiosonde(filepath)
% READ_RADIOSONDE Parses real radiosonde observation files
%
% Output struct sonde fields:
%   sonde.altitude_m : Geopotential height in meters (strictly unique and ascending)
%   sonde.u           : Zonal wind component (m/s) [Positive = Eastward]
%   sonde.v           : Meridional wind component (m/s) [Positive = Northward]
%   sonde.ws          : Total horizontal wind speed (m/s)
%   sonde.wd          : Wind direction (degrees)
%   sonde.temp        : Temperature (deg C)
%   sonde.time        : current recoding time (s)
%   sonde.pressure    : Pressure (hPa)

    if ~exist(filepath, 'file')
        error('Radiosonde file not found at: %s', filepath);
    end

    % Read table ignoring warning about modified column headers
    opts = detectImportOptions(filepath, 'FileType', 'text', 'Delimiter', '\t');
    opts.VariableNamingRule = 'preserve';
    tbl = readtable(filepath, opts);

    raw_alt = tbl{:, 10};    % Geopot [m]
    raw_u   = tbl{:, 8};     % Ws U [m/s]
    raw_v   = tbl{:, 9};     % Ws V [m/s]
    raw_ws  = tbl{:, 6};     % Ws [m/s]
    raw_wd  = tbl{:, 7};     % Wd [deg]
    raw_t   = tbl{:, 4};     % T [deg C]
    raw_p   = tbl{:, 3};     % P [hPa]
    raw_time= tbl{:, 1};     % time [s]

    % Filter out invalid measurements or NaNs
    valid_idx = ~isnan(raw_alt) & ~isnan(raw_u) & ~isnan(raw_v) & (raw_alt > 0);

    % 1. Separate Ascent Phase: Balloons ascend, burst, and then fall back down.
    % We isolate only the ascending portion up to the balloon burst peak altitude.
    [~, max_alt_idx] = max(raw_alt);
    ascent_mask = valid_idx & ((1:length(raw_alt))' <= max_alt_idx);

    alt_ascent = raw_alt(ascent_mask); % Convert meters to kilometers
    u_ascent   = raw_u(ascent_mask);
    v_ascent   = raw_v(ascent_mask);
    ws_ascent  = raw_ws(ascent_mask);
    wd_ascent  = raw_wd(ascent_mask);
    p_ascent   = raw_p(ascent_mask);
    t_ascent   = raw_t(ascent_mask);
    time_ascent   = raw_time(ascent_mask);

    % 2. Enforce Strictly Unique Sample Points for interp1
    % When consecutive seconds record the same altitude, unique() resolves it.
    [unique_alt, uniq_idx] = unique(alt_ascent, 'stable');

    % 3. Sort strictly ascending
    [alt_km, sort_order] = sort(unique_alt, 'ascend');
    uniq_idx = uniq_idx(sort_order);

    % Package into clean output struct
    sonde.u  = u_ascent(uniq_idx);
    sonde.v  = v_ascent(uniq_idx);
    sonde.ws = ws_ascent(uniq_idx);
    sonde.wd = wd_ascent(uniq_idx);
    sonde.pressure  = p_ascent(uniq_idx);
    sonde.temp  = t_ascent(uniq_idx);
    sonde.time  = time_ascent(uniq_idx);
    sonde.altitude_m = alt_km;
    sonde.filepath    = filepath;

    fprintf('Loaded Radiosonde data: %d strictly unique altitude points spanning %.2f to %.2f m\n', ...
        length(alt_km), alt_km(1), alt_km(end));
end
