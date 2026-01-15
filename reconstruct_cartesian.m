function img_rec = reconstruct_cartesian(kspace)
    % kspace: Cartesian sampled k-space data

    % Returns magnitude image via inverse FFT.

    img_rec = abs(fftshift(ifft2(ifftshift(kspace))));  % IFFT and shift 
end
