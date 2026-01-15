function virtual_mri_gui()
% Creates a GUI for phantom generation, MRI acquisition, and result analysis

% Tabs: Phantom and Acquisition | Results and Analysis 

% Shared state variables
phantom_img = [];
img_rec = [];
err_map = [];
mse_val = NaN; psnr_val = NaN; ssim_val = NaN; contrast_val = NaN;
size_val = 256; structure_size = 30;
mode_val = 1; num_spokes = 256; samples_per_spoke = 400;
acq_time = 1000;

%% Phantom and Acquisition Tab

fig_w = 1000; fig_h = 650;
f = figure('Name','Virtual MRI Scanner','NumberTitle','off', 'Units','pixels','Position',[100 100 fig_w fig_h],...
    'MenuBar','none','Resize','off');

tg = uitabgroup('Parent',f,'Units','pixels','Position',[5 5 fig_w-10 fig_h-10]);

tab_phantom_acq = uitab('Parent',tg,'Title','Phantom & Acquisition');
tab_results     = uitab('Parent',tg,'Title','Results / Analysis');

left_col_x = 20;
col_width  = 180;
row_start  = 560;
row_gap    = 40;

% Phantom Controls
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Phantom Type:',...
    'Units','pixels','Position',[left_col_x row_start col_width 20],'HorizontalAlignment','left');
phantom_dropdown = uicontrol('Parent',tab_phantom_acq,'Style','popupmenu',...
    'String',{'Phantom 1','Phantom 2','Brain'},'Units','pixels','Position',[left_col_x+col_width row_start 140 24]);

uicontrol('Parent',tab_phantom_acq,'Style','text','String','Matrix Size (N):',...
    'Units','pixels','Position',[left_col_x row_start-row_gap col_width 20],'HorizontalAlignment','left');
size_dropdown = uicontrol('Parent',tab_phantom_acq,'Style','popupmenu',...
    'String',{'256','512','1024','4096'},'Units','pixels','Position',[left_col_x+col_width row_start-row_gap 140 24]);

uicontrol('Parent',tab_phantom_acq,'Style','text','String','Structure Size:',...
    'Units','pixels','Position',[left_col_x row_start-2*row_gap col_width 20],'HorizontalAlignment','left');
structure_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider',...
    'Min',5,'Max',500,'Value',structure_size,'Units','pixels','Position',[left_col_x+col_width row_start-2*row_gap 200 20],...
    'Callback',@structure_slider_cb);
structure_val_label = uicontrol('Parent',tab_phantom_acq,'Style','text',...
    'String',num2str(structure_size),'Units','pixels','Position',[left_col_x+col_width+210 row_start-2*row_gap 50 20]);

uicontrol('Parent',tab_phantom_acq,'Style','pushbutton','String','Generate Phantom',...
    'Units','pixels','Position',[left_col_x row_start-3*row_gap 140 30],'Callback',@generate_callback);

% Acquisition Controls (Cartesian and Radial) 
acq_col_x = 460;
label_width = 140;
ctrl_width = 100;
slider_width = 220;
row_gap2 = 45; 

% Sampling Mode
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Sampling Mode:',...
    'Units','pixels','Position',[acq_col_x row_start label_width 20],'HorizontalAlignment','left');
mode_dropdown = uicontrol('Parent',tab_phantom_acq,'Style','popupmenu',...
    'String',{'Cartesian','Radial'},'Units','pixels','Position',[acq_col_x+label_width row_start ctrl_width 24],...
    'Callback',@mode_changed);

% Cartesian Controls 
% Line Density (%) slider
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Line Density (%):',...
    'Units','pixels','Position',[acq_col_x row_start-row_gap2 label_width 20],...
    'HorizontalAlignment','left');

line_density_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider',...
    'Min',5,'Max',100,'Value',100,...
    'Units','pixels','Position',[acq_col_x+label_width row_start-row_gap2 slider_width 20],...
    'Callback',@line_density_cb);

line_density_label = uicontrol('Parent',tab_phantom_acq,'Style','text','String','100%',...
    'Units','pixels','Position',[acq_col_x+label_width+slider_width+10 ...
                                 row_start-row_gap2 60 20]);

% Point Density (%) slider
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Point Density (%):',...
    'Units','pixels','Position',[acq_col_x row_start-2*row_gap2 label_width 20],...
    'HorizontalAlignment','left');

point_density_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider',...
    'Min',5,'Max',100,'Value',100,...
    'Units','pixels','Position',[acq_col_x+label_width row_start-2*row_gap2 slider_width 20],...
    'Callback',@point_density_cb);

point_density_label = uicontrol('Parent',tab_phantom_acq,'Style','text','String','100%',...
    'Units','pixels','Position',[acq_col_x+label_width+slider_width+10 ...
                                 row_start-2*row_gap2 60 20]);

uicontrol('Parent',tab_phantom_acq,'Style','text','String','k-Space Width:',...
    'Units','pixels','Position',[acq_col_x row_start-3*row_gap2 label_width 20]);
width_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider',...
    'Min',0.1,'Max',1.0,'Value',1.0,...
    'Units','pixels','Position',[acq_col_x+label_width row_start-3*row_gap2 slider_width 20],...
    'Callback',@width_slider_cb);
width_label = uicontrol('Parent',tab_phantom_acq,'Style','text',...
    'String','1.0',...
    'Units','pixels','Position',[acq_col_x+label_width+slider_width+10 row_start-3*row_gap2 60 20]);

swap_checkbox = uicontrol('Parent',tab_phantom_acq,'Style','checkbox',...
    'String','Swap H/V Lines',...
    'Units','pixels','Position',[acq_col_x row_start-4*row_gap2 150 20]);

% Radial Controls
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Radial Spokes:',...
    'Units','pixels','Position',[acq_col_x row_start-5*row_gap2 label_width 20],'HorizontalAlignment','left');

spoke_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider','Min',8,'Max',6000,'Value',num_spokes,...
    'Units','pixels','Position',[acq_col_x+label_width row_start-5*row_gap2 slider_width 20],...
    'Callback',@spoke_slider_cb);

spoke_label = uicontrol('Parent',tab_phantom_acq,'Style','text','String',num2str(num_spokes),...
    'Units','pixels','Position',[acq_col_x+label_width+slider_width+10 row_start-5*row_gap2 60 20]);

% Samples per Spoke 
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Samples / Spoke:',...
    'Units','pixels','Position',[acq_col_x row_start-6*row_gap2 label_width 20],'HorizontalAlignment','left');

sample_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider','Min',8,'Max',4096,'Value',samples_per_spoke,...
    'Units','pixels','Position',[acq_col_x+label_width row_start-6*row_gap2 slider_width 20],...
    'Callback',@sample_slider_cb);

sample_label = uicontrol('Parent',tab_phantom_acq,'Style','text','String',num2str(samples_per_spoke),...
    'Units','pixels','Position',[acq_col_x+label_width+slider_width+10 row_start-6*row_gap2 60 20]);


% Acquisition Time 
uicontrol('Parent',tab_phantom_acq,'Style','text','String','Acquisition Time (ms):',...
    'Units','pixels','Position',[acq_col_x row_start-7*row_gap2 label_width 20],'HorizontalAlignment','left');

time_slider = uicontrol('Parent',tab_phantom_acq,'Style','slider','Min',1,'Max',16000,'Value',acq_time,...
    'Units','pixels','Position',[acq_col_x+label_width row_start-7*row_gap2 slider_width 20],...
    'Callback',@time_slider_cb);

time_label = uicontrol('Parent',tab_phantom_acq,'Style','text','String',num2str(acq_time),...
    'Units','pixels','Position',[acq_col_x+label_width+slider_width+10 row_start-7*row_gap2 60 20]);


% Run acquisition button
uicontrol('Parent',tab_phantom_acq,'Style','pushbutton','String','Run Acquisition',...
    'Units','pixels','Position',[acq_col_x row_start-8.3*row_gap2 160 35],...
    'Callback',@run_acquisition_cb);


% Preview axis
preview_ax = axes('Parent',tab_phantom_acq,'Units','pixels','Position',[left_col_x 50 360 280]);
title(preview_ax,'Phantom Preview');


%% Results and Analysis Tab
fig_w = 1000; fig_h = 650;  
bottom_margin = 50;

% Image axes
ax_w = 280; ax_h = 280; ax_gap = 40;
ax_y = bottom_margin;  % bottom row
ax1 = axes('Parent',tab_results,'Units','pixels','Position',[50 ax_y ax_w ax_h]);   % Phantom
ax2 = axes('Parent',tab_results,'Units','pixels','Position',[50+ax_w+ax_gap ax_y ax_w ax_h]);  % Reconstructed
ax3 = axes('Parent',tab_results,'Units','pixels','Position',[50+2*(ax_w+ax_gap) ax_y ax_w ax_h]);  % Error Map

% Labels for axes
label_h = 20;
uicontrol('Parent',tab_results,'Style','text','String','Original Phantom',...
    'Units','pixels','Position',[50 ax_y-25 ax_w label_h],'HorizontalAlignment','center','FontWeight','bold');
uicontrol('Parent',tab_results,'Style','text','String','Reconstructed Image',...
    'Units','pixels','Position',[50+ax_w+ax_gap ax_y-25 ax_w label_h],'HorizontalAlignment','center','FontWeight','bold');
uicontrol('Parent',tab_results,'Style','text','String','Error Map',...
    'Units','pixels','Position',[50+2*(ax_w+ax_gap) ax_y-25 ax_w label_h],'HorizontalAlignment','center','FontWeight','bold');


% Metrics panel
metrics_panel_w = 280; metrics_panel_h = 250; 
metrics_panel = uipanel('Parent',tab_results,'Title','Metrics','Units','pixels',... 
    'Position',[50 fig_h-metrics_panel_h-40 metrics_panel_w metrics_panel_h]); 
metrics_box = uicontrol('Parent',metrics_panel,'Style','text', 'String', {'MSE: ---', 'PSNR: --- dB', 'SSIM: ---'}, ...
    'Units','pixels', 'Position',[10 10 metrics_panel_w-20 metrics_panel_h-30], ... 
    'HorizontalAlignment','left', 'FontSize',10, 'Max', 10, 'Min', 1);            


% Acquisition Parameters panel
params_panel_w = 300; 
params_panel_h = 200;  
params_panel = uipanel('Parent',tab_results,'Title','Acquisition Parameters','Units','pixels',...
    'Position',[fig_w-params_panel_w-50 fig_h-params_panel_h-40 params_panel_w params_panel_h]);  

params_box = uicontrol('Parent',params_panel,'Style','text','String','Sampling Parameters: ---',...
    'Units','pixels','Position',[10 10 params_panel_w-20 params_panel_h-30],... 
    'HorizontalAlignment','left','FontSize',10,'Max',2);


% SI Profile panel
si_panel_w = 260; 
si_panel_h = 140;
si_panel_x = (fig_w - si_panel_w)/2;
si_panel_y = fig_h - si_panel_h - 40;

si_panel = uipanel('Parent',tab_results,'Title','SI Profile','Units','pixels',...
    'Position',[si_panel_x si_panel_y si_panel_w si_panel_h]);

uicontrol('Parent',si_panel,'Style','text','String','Profile Direction:',...
    'Units','pixels','Position',[10 si_panel_h-40 120 20],'HorizontalAlignment','left');

profile_dir_dropdown = uicontrol('Parent',si_panel,'Style','popupmenu',...
    'String',{'Horizontal','Vertical'},...
    'Units','pixels','Position',[140 si_panel_h-40 100 20]);

uicontrol('Parent',si_panel,'Style','text','String','Line Index:',...
    'Units','pixels','Position',[10 si_panel_h-70 120 20],'HorizontalAlignment','left');

line_idx_dropdown = uicontrol('Parent',si_panel,'Style','popupmenu','String',{'1'},...
    'Units','pixels','Position',[140 si_panel_h-70 100 20]);

uicontrol('Parent',si_panel,'Style','pushbutton','String','Plot SI Profile',...
    'Units','pixels','Position',[80 si_panel_h-100 100 30],...
    'Callback',@plot_profile_callback);


% Open Images in Window button
uicontrol('Parent',tab_results,'Style','pushbutton',...
    'String','Open Images in Window',...
    'Units','pixels','Position',[si_panel_x si_panel_y-50 180 35],...
    'Callback',@open_images_callback);


%% Inital UI State
% Set default dropdowns
set(size_dropdown,'Value',1); % 256
set(phantom_dropdown,'Value',1);

% Clear preview initially
cla(preview_ax); text(0.5,0.5,'No phantom yet','Parent',preview_ax,'HorizontalAlignment','center');


%% Callbacks
    function structure_slider_cb(src,~)
        % update structure size
        structure_size = round(get(src,'Value'));
        set(structure_val_label,'String',num2str(structure_size));
    end

    function generate_callback(~,~)
        % read user selections and generate phantom 
        phantom_opts = get(phantom_dropdown,'String');
        pval = phantom_opts{get(phantom_dropdown,'Value')};
        if strcmpi(pval,'brain')
            type = 'brain'; 
        else 
            type = lower(strrep(pval,' ','')); 
        end 
        opts = get(size_dropdown,'String');
        size_val = str2double(opts{get(size_dropdown,'Value')});
        structure_size = round(get(structure_slider,'Value'));

        % create phantom
        if strcmpi(type,'brain')
            phantom_img = load_brain_image(size_val);
        else
            phantom_img = generate_phantom(type, size_val, structure_size);
        end

        % preview
        axes(preview_ax); imshow(phantom_img,[]); title(preview_ax,'Phantom Preview');

        % update line index dropdown for results tab
        N = size(phantom_img,1);
        line_indices = arrayfun(@num2str, 1:N, 'UniformOutput', false);
        set(line_idx_dropdown,'String',line_indices,'Value',round(N/2));

        % also show phantom in results tab axis
        axes(ax1); imshow(phantom_img,[]); title(ax1,'Original Phantom');
    end

    function line_density_cb(src,~)
        % update line density label 
        val = round(get(src,'Value'));
        set(line_density_label,'String',sprintf('%d%%',val));
    end
    
    function point_density_cb(src,~)
        % update point density label 
        val = round(get(src,'Value'));
        set(point_density_label,'String',sprintf('%d%%',val));
    end

    function mode_changed(src,~)
        % store sampling mode 
        mode_val = get(src,'Value');
    end

    function width_slider_cb(src,~)
        % update k-space width label 
        width_factor = get(src,'Value');
        set(width_label,'String',sprintf('%.2f',width_factor));
    end
    
    function out = ternary(cond, a, b)
        % simple ternary 
        if cond, out = a; else, out = b; end
    end

    function spoke_slider_cb(src,~)
        % update spoke count label 
        num_spokes = round(get(src,'Value'));
        set(spoke_label,'String',num2str(num_spokes));
    end

    function sample_slider_cb(src,~)
        % update sample count label 
        samples_per_spoke = round(get(src,'Value'));
        set(sample_label,'String',num2str(samples_per_spoke));
    end

    function time_slider_cb(src,~)
        % update acquisition time 
        acq_time = round(get(src,'Value'));
        set(time_label,'String',num2str(acq_time));
    end

    function run_acquisition_cb(~,~)
        % run chosen sampling mode and reconstruct 
        if isempty(phantom_img)
            errordlg('Generate phantom first.','Error'); 
            return;
        end
    
        % Get acquisition parameters
        line_density  = get(line_density_slider,'Value');   % 5..100
        point_density = get(point_density_slider,'Value');  % 5..100
        swap_axes = get(swap_checkbox, 'Value');   % 0 or 1
        width_factor = get(width_slider,'Value');
        mode_val = get(mode_dropdown,'Value'); % 1 Cartesian, 2 Radial
        num_spokes = round(get(spoke_slider,'Value'));
        samples_per_spoke = round(get(sample_slider,'Value'));
        acq_time = round(get(time_slider,'Value'));  % in ms
    
        % Compute k-space & reconstruct 
        if mode_val == 1  % Cartesian
            k_cartesian = sampling_cartesian(phantom_img, line_density, point_density, acq_time, swap_axes, width_factor);
            img_rec = reconstruct_cartesian(k_cartesian);
        else  % Radial
            [k_radial, coords] = sampling_radial(phantom_img, num_spokes, samples_per_spoke, acq_time);
            img_rec = reconstruct_radial(k_radial, coords, size_val);  
        end

        % Compute error map & metrics
        err_map = abs(phantom_img - img_rec);
        [mse_val, psnr_val, ssim_val] = compute_metrics(phantom_img, img_rec);
        contrast_val = compute_contrast(phantom_img);
        contrast_rec = compute_contrast(img_rec);

        % Compute Signal Intensities for reporting              
        roi1_mask = phantom_img < 0.1;  % outside, 0
        roi2_mask = phantom_img > 0.25 & phantom_img < 0.75;  % circle 0.5
        roi3_mask = phantom_img > 0.75;  % rectangle or circles 1.0
        
        % SI for phantom 
        SI_phantom = [
            mean(phantom_img(roi1_mask)), ...
            mean(phantom_img(roi2_mask)), ...
            mean(phantom_img(roi3_mask))
        ];
        
        % SI for reconstructed image 
        SI_recon = [
            mean(img_rec(roi1_mask)), ...
            mean(img_rec(roi2_mask)), ...
            mean(img_rec(roi3_mask))
        ];
    
        % Update axes (images) 
        axes(ax1); imshow(phantom_img,[]); 
        axes(ax2); imshow(img_rec, [], 'Parent', ax2);
        mode_str = {'Cartesian','Radial'};
        axes(ax3); imshow(err_map,[]); 
    
        % Update metrics panel
        set(metrics_box,'String', sprintf([ ...
            'MSE: %.4g\n' ...
            'PSNR: %.2f dB\n' ...
            'SSIM: %.4f\n' ...
            '\nPhantom Contrast: %.4f\n' ...
            'Reconstruction Contrast: %.4f\n' ...
            '\nSI (Outside / Circle / Inside):\n' ...
            '  Phantom:        %.4f   %.4f   %.4f\n' ...
            '  Reconstruction: %.4f   %.4f   %.4f\n' ...
        ], ...
        mse_val, psnr_val, ssim_val, ...
        contrast_val, contrast_rec, ...
        SI_phantom(1), SI_phantom(2), SI_phantom(3), ...
        SI_recon(1), SI_recon(2), SI_recon(3)));

        % Update Acquisition Parameters panel
        if mode_val == 1  % Cartesian
            radial_str = 'N/A';
            samples_str = 'N/A';
            line_density_str = num2str(line_density);
            point_density_str = num2str(point_density);
            swap_str = ternary(swap_axes, 'Yes', 'No');
            width_str = sprintf('%.2f', width_factor);
        else  % Radial
            radial_str = num2str(num_spokes);
            samples_str = num2str(samples_per_spoke);
            line_density_str = 'N/A';
            point_density_str = 'N/A';
            swap_str = 'N/A';
            width_str = 'N/A';
        end
    
        param_str = sprintf(['Mode: %s\nMatrix Size: %d\n' ...
            'Structure Size: %d\nRadial Spokes: %s\nSamples/Spoke: %s\n' ...
            'Line Density: %s\nPoint Density: %s\nSwap H/V: %s\nk-Space Width: %s\nAcq Time: %d ms'], ...
            mode_str{mode_val}, size_val, structure_size, ...
            radial_str, samples_str, line_density_str, point_density_str, ...
            swap_str, width_str, acq_time);
    
        set(params_box,'String',param_str);
    
        tg.SelectedTab = tab_results;  % auto go to results/analysis tab 
    
        % Update preview
        axes(preview_ax); imshow(phantom_img,[]); title(preview_ax,'Phantom Preview');

    end

    function plot_profile_callback(~,~)
        % plot SI profile along selected row or column 
        if isempty(phantom_img) || isempty(img_rec)
            errordlg('Generate and run acquisition first.','Error'); 
            return;
        end
    
        dir_val = get(profile_dir_dropdown,'Value');   % 1=horizontal, 2=vertical
        strs = get(line_idx_dropdown,'String');
        idx = get(line_idx_dropdown,'Value');
        line_idx = str2double(strs{idx});
    
        % SI profile function
        [profile_phantom, profile_recon] = compute_si_profile(phantom_img, img_rec, dir_val, line_idx);
    
        % Axis label based on direction
        if dir_val == 1
            xlabel_str = 'Column Index';
        else
            xlabel_str = 'Row Index';
        end
    
        % Plot profiles
        figure('Name','SI Profile','NumberTitle','off');
        plot(profile_phantom,'b','LineWidth',1.2); hold on;
        plot(profile_recon,'r--','LineWidth',1.2); hold off;
        legend('Phantom','Reconstructed'); grid on;
    
        dir_options = get(profile_dir_dropdown,'String');
        title(sprintf('Signal Intensity Profile (%s, Line %d)', ...
            dir_options{dir_val}, line_idx));
    
        xlabel(xlabel_str); 
        ylabel('Intensity');
    end


    function open_images_callback(~,~)
        % open phantom, reconstruction, error map in a separate window for comparisons 
        if isempty(phantom_img) || isempty(img_rec)
            errordlg('No images available. Run acquisition first.','Error');
            return;
        end
    
        figure('Name','MRI Results','NumberTitle','off', 'Position',[900 600 605 190]);  
    
        % Phantom 
        subplot(1,3,1);
        imshow(phantom_img,[]);
        title('Phantom (Original)', 'FontSize', 12, 'FontWeight', 'bold');
    
        % Reconstructed Image 
        subplot(1,3,2);
        imshow(img_rec,[]);
        title('Reconstructed Image', 'FontSize', 12, 'FontWeight', 'bold');
    
        % Error Map
        subplot(1,3,3);
        imshow(err_map,[]);
        title('Error Map', 'FontSize', 12, 'FontWeight', 'bold');
    end


end

