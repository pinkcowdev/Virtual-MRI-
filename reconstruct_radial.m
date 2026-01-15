function img_rec = reconstruct_radial(k_radial, coords, N)
    % k_radial: radial k-space samples
    % coords: struct with normalized kx, ky sample positions
    % N: output Cartesian grid size

    % Reconstructs image using Kaiser–Bessel gridding and inverse FFT.

    % Map normalized coords to Cartesian indices 
    x = (coords.kx + 0.5) * (N - 1) + 1;   % size: num_spokes x samples
    y = (coords.ky + 0.5) * (N - 1) + 1;

    k_cart = zeros(N, N);  % cartesian k-space grid
    wgt = zeros(N, N);  % weight accumulation grid 

    % Kaiser–Bessel gridding 
    W = 4;  % kernel width in grid units
    halfW = W / 2;

    % Kaiser–Bessel shape parameter 
    beta = pi * sqrt((W^2 / 4) - 0.8);
    I0beta = besseli(0, beta);  % normalization

    nSamplesTotal = numel(k_radial);

    % Loop over all radial samples 
    for idx = 1:nSamplesTotal
        xf  = x(idx);
        yf  = y(idx);
        val = k_radial(idx);

        % Kernel support window around samples (xf, yf)
        ix_min = max(1, ceil(xf - halfW));
        ix_max = min(N, floor(xf + halfW));
        iy_min = max(1, ceil(yf - halfW));
        iy_max = min(N, floor(yf + halfW));

        % Accumulate weighted contributions 
        for ix = ix_min:ix_max
            dx = abs(ix - xf);
            wx = kb1d(dx, W, beta, I0beta);
            if wx == 0, continue; end

            for iy = iy_min:iy_max
                dy = abs(iy - yf);
                wy = kb1d(dy, W, beta, I0beta);
                if wy == 0, continue; end

                w = wx * wy;

                k_cart(iy, ix) = k_cart(iy, ix) + val * w;
                wgt(iy, ix)    = wgt(iy, ix) + w;
            end
        end
    end

    % Normalize by accumulated weights
    wgt(wgt == 0) = 1;
    k_cart = k_cart ./ wgt;

    img_rec = abs(fftshift(ifft2(ifftshift(k_cart))));  % inverse FFT 
end


% 1D Kaiser–Bessel kernel
function w = kb1d(x, W, beta, I0beta)
    % x: distance from sample
    % W: kernel width
    % beta: shape parameter
    % I0beta: normalization constant

    % Computes 1D Kaiser–Bessel kernel value.

    if x > W/2
        w = 0;
        return;
    end

    t = sqrt(1 - (2*x/W).^2);  % argument in [0,1]
    w = besseli(0, beta * t) / I0beta;  % normalized 
end
