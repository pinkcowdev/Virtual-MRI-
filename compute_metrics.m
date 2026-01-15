function [mse_val, psnr_val, ssim_val] = compute_metrics(original, reconstructed)
    % original: reference image
    % reconstructed: image to compare
    % returns MSE, PSNR, and SSIM metrics
    
    % Computes standard image quality metrics between two images.

    % Ensure double
    original = double(original);
    reconstructed = double(reconstructed);

    % MSE
    diff = original - reconstructed;
    mse_val = mean(diff(:).^2);

    % PSNR
    maxI = max(original(:));
    if mse_val == 0
        psnr_val = Inf;
    else
        psnr_val = 10 * log10(maxI^2 / mse_val);
    end

    % SSIM
    if exist('ssim', 'file')
        ssim_val = ssim(reconstructed, original);
    else
        ssim_val = NaN;
    end
end