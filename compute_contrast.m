function val = compute_contrast(img)
    % img: input image matrix
    % val: computed contrast value using two ROIs

    % Computes a simple contrast metric using mean intensities of two regions.

    N = size(img,1);  % image height 
    r = max(3, round(N*0.03));  % ROI half size 

    % First ROI centered at 25% of image
    roi1 = img(round(N*0.25)-r:round(N*0.25)+r, round(N*0.25)-r:round(N*0.25)+r);
    
    % Second ROI centered at 75% of image
    roi2 = img(round(N*0.75)-r:round(N*0.75)+r, round(N*0.75)-r:round(N*0.75)+r);
    
    % Mean intensities 
    SI1 = mean(roi1(:)); 
    SI2 = mean(roi2(:));

    val = (SI1 - SI2) / (SI1 + SI2);  % contrast formula 
end
