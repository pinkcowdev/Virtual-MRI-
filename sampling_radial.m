function [k_radial_sampled, coords] = sampling_radial(img, max_spokes, max_samples, total_acq_time)
    % img: input image
    % max_spokes: maximum number of radial spokes
    % max_samples: maximum samples per spoke
    % total_acq_time: simulated acquisition time in ms

    % Returns bilinearly sampled radial k-space and normalized coords.

    img = double(img);
    N = size(img,1);

    k_full = fftshift(fft2(ifftshift(img)));  % full k-space 

    % Time scaling 
    full_time = 1000;  % full time 
    frac = min(total_acq_time / full_time, 1);  % fraction usable 

    num_spokes = max(4, round(max_spokes * frac));
    samples_per_spoke = max(8, round(max_samples * frac));

    % Radial coords
    theta = linspace(0, pi, num_spokes);  % spoke angles 
    r = linspace(-0.5, 0.5, samples_per_spoke);  % radius positions 

    [R, T] = meshgrid(r, theta);

    % Normalized coords 
    kx = R .* cos(T);
    ky = R .* sin(T);

    % Convert to pixel indices 
    x = (kx + 0.5)*(N-1) + 1;
    y = (ky + 0.5)*(N-1) + 1;

    k_radial_sampled = zeros(num_spokes, samples_per_spoke);
    
    % Bilinear interpolation at each (x,y)
    for i = 1:num_spokes
        for j = 1:samples_per_spoke

            xf = x(i,j);
            yf = y(i,j);

            x1 = floor(xf); x2 = ceil(xf);
            y1 = floor(yf); y2 = ceil(yf);

            x1 = max(min(x1, N),1);
            x2 = max(min(x2, N),1);
            y1 = max(min(y1, N),1);
            y2 = max(min(y2, N),1);

            wx2 = xf - x1; wx1 = 1 - wx2;
            wy2 = yf - y1; wy1 = 1 - wy2;

            k_radial_sampled(i,j) = ...
                k_full(y1,x1)*wx1*wy1 + ...
                k_full(y1,x2)*wx2*wy1 + ...
                k_full(y2,x1)*wx1*wy2 + ...
                k_full(y2,x2)*wx2*wy2;
        end
    end

    coords.kx = kx;
    coords.ky = ky;
end
