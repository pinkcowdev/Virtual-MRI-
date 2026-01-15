function [profile_phantom, profile_recon] = compute_si_profile(phantom_img, img_rec, dir_val, line_idx)
    % phantom_img: original phantom image
    % img_rec: reconstructed image
    % dir_val: 1 = horizontal profile, otherwise vertical
    % line_idx: index of the row/column sampled

    % Returns intensity profiles from phantom and reconstructed images.
    
    if dir_val == 1
        profile_phantom = phantom_img(line_idx,:);  % horizontal 
        profile_recon = img_rec(line_idx,:);
    else
        profile_phantom = phantom_img(:,line_idx);  % vertical 
        profile_recon = img_rec(:,line_idx);
    end
end
