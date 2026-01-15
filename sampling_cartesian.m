function kspace_sampled = sampling_cartesian(img, line_density_pct, point_density_pct, total_acq_time, swap_axes, width_factor)
    % img: input image
    % line_density_pct: percent of k-space rows to sample
    % point_density_pct: percent of points per row to sample
    % total_acq_time: simulated acquisition time in ms
    % swap_axes: if true, swap sampling orientation
    % width_factor: optional k-space cropping factor

    % Samples Cartesian k-space under time and density constraints.

    if nargin < 5, swap_axes   = false; end
    if nargin < 6, width_factor = 1.0; end

    [N, M] = size(img);
    k_full = fftshift(fft2(ifftshift(img)));  % full k-space 

    % Optional central crop
    if width_factor < 1
        W  = round((N * width_factor) / 2);
        cx = round(N/2);
        mask = zeros(N,M);
        mask(cx-W:cx+W, cx-W:cx+W) = 1;
        k_full = k_full .* mask;
    end

    % Time Scaling 
    base_time = 1000 / 256;  % ms per line
    t_full = base_time * N;  % full time 
    frac_time = min(total_acq_time / t_full, 1);  % fraction usable

    max_rows = max(1, round(frac_time * N));  % rows allowed
    max_cols = max(1, round(frac_time * M));  % cols allowed 

    % Density sliders apply directly
    useR = max(1, round((line_density_pct  / 100) * max_rows));
    useC = max(1, round((point_density_pct / 100) * max_cols));

    % Build index vectors
    rows_sel = unique(round(linspace(1, N, useR)));
    cols_sel = unique(round(linspace(1, M, useC)));

    % Allocate output
    kspace_sampled = zeros(N, M);

    % Swap orientation 
    if swap_axes
        rs = cols_sel(cols_sel <= N);
        cs = rows_sel(rows_sel <= M);
        kspace_sampled(rs, cs) = k_full(rs, cs);
    else
        kspace_sampled(rows_sel, cols_sel) = k_full(rows_sel, cols_sel);
    end
end
