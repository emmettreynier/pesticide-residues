# CA Pesticide Residues

California has tested food samples at various retail locations around the state for pesticide residues. The initial goal of this repo is simply to explore the data a bit. The data are available from [here](https://www.cdpr.ca.gov/reports-directory/). My own search suggests that they have posted data for 2020, 2021, 2022, and 2023. 2020 to 2022 have names like "Annual Residue Data 2020" which then takes you to a page with a link to download an excel file. 2023 is a bit different, called "2023 California Pesticide Residue Monitoring Program Report" which then has a link to a report as well as raw data. 

Here is a rough outline of our plan:   
1. Search the reports directory to make sure that no other years besides 2020-2023 are available 
2. Download the data for all years that we find  
3. Read the raw data and understand their structure  
4. Harmonize across all years and combine into one file  
5. Make descriptive tables and figures that tell us what is there  
   - Foods sampled: Both the types of foods and where the food was grown     
   - Pesticide detections: counts of any detection, mean conditional on detection, possibly aggregated into pesticide classes    
   - Locations sampled from: types of stores and a map of them  
   - Time: the time of year samples were taken, time series with counts of samples  


The USDA has a similar national program (or at least, from a number of states). We should try to download and harmonize these data, which are available for many more years than the CA data. Zip files are available here:

https://www.ams.usda.gov/datasets/pdp/pdpdata
