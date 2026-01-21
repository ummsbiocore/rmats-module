# rMATS module
#### Performs differential differential splicing analysis on RNA-seq data ([<span style="color:blue">documentation</span>](https://github.com/Xinglab/rmats-turbo/blob/v4.3.0/README.md)).

##### **Module Input:**
1) BAM inputs generated from aligning RNA-seq data.
2) Annotation file  in gtf format
3) Read Length in bp for RNA-seq data.
4) A "groups" file which contains sample information. **Requirements:** 
		* Tab or comma separated (TSV, CSV) with a header.
		* **sample_name** and **group** columns are required.
		* Each sample_name must appear as a column in the header of the counts file.
		* Additional columns can be included which contain metadata about each sample.
		* Values in **sample_name** column cannot contain spaces.
5) A "comparison" file which specifies which groups to compare for splicing analysis. **Requirements**:  
		* Tab or comma separated (TSV, CSV) with a header.
		* column names are exactly:
  
		 | controls | treats | names | 
	 
		* The values in treats and controls columns must exist in the **group** column.
		* The names column will control the prefix of output files.
		* The controls column will be used as the "denominator" during calculations.
		* The **names** column cannot contain characters that are forbidden in file names (spaces, %)