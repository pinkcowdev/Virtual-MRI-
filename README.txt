In this zip file should be
A folder called MedIm2025_Code_MRI_Makers_JYAA
	This readme file
	The MATLAB Code titled  virtual_mri_gui 
				compute_contrast
				compute_metrics
				compute_si_profile
				draw_circle
				draw_rectangle
				generate_phantom
				load_brain_image
				reconstruct_cartesian
				reconstruct_radial
				sampling_cartesian
				sampling_radial
A Word file called MedIm2025_Report_MRI_Makers_JYAA.docx 
A PowerPoint file called MedIm2025_powerpoint_MRI_Makers_JYAA.pptx
An MP4 filled called MedIm2025_presentation_MRI_Makers_JYAA.mp4 

To run the code, open the MedIm2025_Code_MRI_Makers_JYAA folder, the virtual_mri_gui code, then the console. Then execute the virtual_mri_gui code.

After the code runs, a GUI should appear named Virtual MRI Scanner, you should be on the "Phantom & Acquisition" tab. 
Choose the phantom variables you would like then press the "Generate Phantom" button.
	After this, you should see the original, ground truth phantom. 
Then, choose the acquisition variables you like then press the "Run Acquisition" button.
You should automatically be taken to the "Results/Analysis" tab. 
	Here you will see the Original Phantom, Reconstructed Image, and Error Map.
			  the Metrics Panel
			  the SI Profile Panel, here you can choose the profile direction and line index and press the "Plot SI Profile" button. 
                              Then a new window with the graph will pop up named "SI Profile."
                          the Acquisition Parameters Panel,
			  an "Open Images in Window" button,
			      this button will open the three images (the phantoms and error map) in a new window for easy comparisons to new reconstructions.

A Note: 
Some reconstructions take longer than others, cartesian is the fastest with some very minor lagging as the matrix size increases.
Radial can become very slow, taking 3-6 minutes for the reconstructions of higher matrix sizes. 

	
We created this code using MATLAB online, but we also ran the code on our own installed MATLABs. 
This is the MATLAB version and packages I have installed:
MATLAB Version: 25.2.0.2998904 (R2025b)
MATLAB License Number: 972711
Operating System: Microsoft Windows 11 Home Version 10.0 (Build 22631)
Java Version: Java is not enabled
----------------------------------------------------------------------
MATLAB                                                Version 25.2        (R2025b)
Database Toolbox                                      Version 25.2        (R2025b)
Deep Learning HDL Toolbox                             Version 25.2        (R2025b)
Deep Learning Toolbox                                 Version 25.2        (R2025b)
Image Processing Toolbox                              Version 25.2        (R2025b)
MATLAB Coder                                          Version 25.2        (R2025b)
MATLAB Compiler                                       Version 25.2        (R2025b)
MATLAB Compiler SDK                                   Version 25.2        (R2025b)
MATLAB Report Generator                               Version 25.2        (R2025b)
MATLAB Test                                           Version 25.2        (R2025b)
Medical Imaging Toolbox                               Version 25.2        (R2025b)

