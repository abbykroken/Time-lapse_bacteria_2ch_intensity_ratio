//// by ABBY KROKEN, 2026/////


///// This script works on a single time-series to identify bacteria-sized objets in channel 1, and report the intensity of those objects in channel 2.
///// It assumes you have opened an image and have it selected.


rawImg = getTitle();
close("\\Others");
run("Clear Results");

//create GFP channel duplicates for thresholding
run("Duplicate...", "title=GFP duplicate channels=1");
run("Duplicate...", "title=GFP-measure duplicate channels=1");

selectImage("RawImg");
//copy and paste image name above (again)
run("Duplicate...", "title=RFP duplicate channels=2");


//map bacteria in channel 1
selectImage("GFP");
setAutoThreshold("Triangle dark stack"); //consider adjusting based on image histogram
run("Convert to Mask", "method=Triangle background=Dark");
run("Analyze Particles...", "size=0.2-5 show=Masks exclude stack"); //remove objects out of size range - may need adjustment depending on image magnification

//create a NaN mask for channel 1 and channel 2
imageCalculator("Divide create 32-bit stack", "Mask of GFP","Mask of GFP"); //NaN mask generated
imageCalculator("Multiply create 32-bit stack", "RFP","Result of Mask of GFP"); //NaN mask multiplied by channel 1
imageCalculator("Multiply create 32-bit stack", "GFP-measure","Result of Mask of GFP"); //NaN mask multiplied by channel 2

//find the number of frames
selectImage("Result of RFP");
getDimensions(width, height, channels, slices, frames);

//loop through each frame and record the intensity of channel 2 (mScarlet) and channel 1 (GFP)
for (i = 1; i < frames+1; i++) {

	selectImage("Result of RFP");
	setSlice(i);
	getStatistics(area, meanR, min, max, std, histogram);
	setResult("Frame", nResults, i);
	setResult("Mean mScarlet", nResults-1, meanR);
	
	selectImage("Result of GFP-mesure");
	setSlice(i);
	getStatistics(area, meanG, min, max, std, histogram);
	setResult("Frame", nResults-1, i);
	setResult("Mean GFP", nResults-1, meanG);
	
	setResult("Ratio", nResults-1, meanR/meanG);

}