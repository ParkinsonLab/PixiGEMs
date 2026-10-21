# PixiGEMs
PixiGEMs is a metagenomic pipeline that generates genome-scale metabolic models from raw paired-end sequencing reads.

# Set-up
1. [NOT YET] Clone the github repository so you have access to the necessary files: <code>git clone https://github.com/</code>
    - currently have to download the files manually
2. Make sure you have pixi installed: https://pixi.prefix.dev/latest/installation/. 

## Preparing Databases
All databases should be accessible from the directory you will be running the pipleine (here called the working directory). 
Each database should have read and write permissions.

1. **Host Reference Genome**

    The host genome will be used to remove host reads during data cleaning with BBDuk. For example, if you are working with a human microbiome sample download a human reference genome. 
      - Host genomes can be found on the NCBI website.
      - If needed, unzip the downloaded file. A `*.fna` fasta file should be visible.

2. **Kraken Database**

    This database will be used for taxonomic classification of unbinned data after cleaning and host filtering with BBDuk.
      - Download the desired database https://benlangmead.github.io/aws-indexes/k2
      - This code was tested using the Standard database relased on 2/26/2026
      - Unzip the database (ex. <code> tar -xvzf standard_data.tar.gz </code>) and place files in desired directory.

    Datbase directory will be referred to as <code>Kraken_database</code>

4. **CheckM Database**

    This database will be used for checking bin quality with MetaWRAP. Download and unzip the database using the following code:
      ```
      cd checkm_database
      wget https://data.ace.uq.edu.au/public/CheckM_databases/checkm_data_2015_01_16.tar.gz
      tar -xvf *.tar.gz
      rm *.gz
      cd ../
      ```
            
5. **GTDB Database** 
    
    This database will be used for taxonomic classification of binned data.
      - Available databases and releases can be found at https://gtdb.ecogenomic.org/downloads 
      - This code was tested using the Europe 2026 release: https://data.gtdb.aau.ecogenomic.org/releases/release226/
      - Unzip the database (ex. <code> tar -xvzf gtdbtk_r226_data.tar.gz </code>) and move files in the desired directory.

    The datbase directory will be referred to as <code>GTDB_database/releaseName</code>.

# Set-Up Pixi Workspace (Automatic Tool Installations and Pixi Environment Creation)
1. Create a directory for the pixi workspace. You can use any name, in this example we chose `pixigems`
    ```
    pixi init pixigems
    cd pixigems
    ```
2. Copy the pixi.toml file from this github repository to the `pixigems` folder and overwrite the existing pixi.toml file.

4. Install the workspace <code>pixi install</code>
    - If you receive and HTTP error one of the necessary servers for environment creation is currently unaccessible. Try again later.

5. Check the installation and complete installation of each environment by activating the shell workspaces:
   ```shell
   pixi shell
   exit
   pixi shell -e gtdbtk
   exit
   pixi shell -e metawrap
   exit
   pixi shell -e bakta
   exit
   pixi shell -e deepec
   exit
   ```
   - You may receive a warning about post-link scripts for the deepec environment, you can safely ignore this warning.
     
7. Link the CheckM database and test it.
   ```
    pixi shell -e metawrap
    checkm data setRoot /your_dir_to_database/checkm_database
    checkm test test_checkm # make sure every test says [passed] (if not, check directories)
    exit
    ```
8. Install the Bakta database. This step is only needed if you do not have a version of the full Bakta database downloaded and accessible to the project working directory.
   ```
   pixi shell -e bakta
   # create or move to the directory where you are going to install the DB
   mv bakta_db
   bakta_db download --type full
   exit
   ```

   
## Gapseq Installation
1. Clone the gapseq repository using the following code: <code>git clone https://github.com/jotech/gapseq</code>
2. Move gapseq to the desired location on your device
3. Add gapseq to your path by adding the following line to your bashrc file: <code>export PATH="$PATH:your_path/gapseq"</code>
4. Activate the default pixi workspace, enter R, and add GenomeInfoDbData
    ```
    cd your_path/pixigems
    pixi shell
    R
    BiocManager::install("GenomeInfoDbData") #when asked for installation changes to be made, select all (a)
    library("GenomeInfoDbData")
    q() # do not save workspace
    ```
5. Change to the gapseq directory (stay inside the default pixi shell from 4) and update the Archaea and Bacteria sequences
    ```
    cd path_to_gapseq/gapseq
    src/update_sequences.sh -t Archaea
    src/update_sequences.sh -t Bacteria
    ```
6. Install CPLEX
  - Download CPLEX from IBM https://academic.ibm.com/a2mt/email-auth#/ 
    - You will be prompted to enter your email address and create an IBM account. This is necessary to access CPLEX but the software is free for all students and academics.
    - Once your account is created navigate to your profile page.
    - On the left-hand side select "Data Science"
    - Select the CPLEX package, and download link
    - On the download page, select the correct version for your machine and the HTTP option, in our case CPLEX Studio 22.12 for linux_x86_64.
    - Download the software and move it to your desired directory
  - If you exited out of the pixi shell, activate pixi environment <code>pixi shell -m your_path/pixigems</code>
  - Install the software by running <code>bash cplex_studio2212.linux_x86_64.bin</code> (cplex file has to match the one you downloaded). Follow the on-screen instructions.
  - Install cobrarCPLEX for use with gapseq (https://github.com/Waschina/cobrarCPLEX/tree/main) inside of the pixi shell. Replace your_cplex_dir with the appropriate path. When installing cplex a new directory named cplex is created. Your path may need to include cplex twice (e.g. cplex/cplex). 
      ```
      R
      remotes::install_github("Waschina/cobrarCPLEX", configure.args="--with-cplex-dir=/your_cplex_dir/cplex") # update all
      q() # do not save workspace
      ```
7. Run a gapseq test <code>gapseq test</code>. The output should show that all tests were passed, and CPLEX was found. If gapseq was correctly added to your path, this should be able to be run from any directory. You can now <code>exit</code> the pixi environment

## DeepEC (DeepProZyme) installation
   1. Clone their repository:
    <code>git clone https://github.com/kaistsystemsbiology/DeepProZyme.git</code>
   2. Change directory to DeepEC:
    <code>cd DeepProZyme</code>
   3. Create Rostlab directory:
    <code>mkdir Rostlab</code>
   4. Change directory to Rostlab
    <code>cd Rostlab</code>
   5. Clone model:
    <code>git clone https://huggingface.co/Rostlab/prot_bert_bfd</code>
   After installing you would have to copy or symlink some of the DeepEC folders to your working directory. See "File structure" below.

## Snakemake profile & cache folder
To run the pipeline on a HPC you need a snakemake profile.
1. In your home directory, create a folder called snakemake <code>mkdir snakemake</code>
2. Copy the file config.yaml from this github (inside snakemake_profile folder) to the snakemake directory
3. Edit file where needed (i.e. to match your HPC account information)

Some HPCs have their cache directory set to the home directory. However if home directory cannot be modified from computing nodes snakemake will fail as it cannot write into the cache. To overcome this issue you can add the following line to your bash profile (`.bashrc`): `export XDG_CACHE_HOME=/scratch/your_path/to_new_cache`, to specify a new cache directory that can be modified. Note that the cache directory must exist, so you have to created first if it is not already present.

# Set-Up Project Workspace and Run Pipeline
Create your working directory anywhere on your device. This will store all the pipeline's data and results. In this example the name of our working directory will be <code>project_dir</code>.
    ```
    mkdir project_dir
    cd project_dir
    ```

## File structure
 Folder names surrounded by ** must be named exactly as written. 

 The folder project_dir/model is a symlink using the following code: <code>ln -s path_to_where_you_installed_deepec/DeepProZyme/model</code>

 The folder project_dir/Rostlab is a symlink using the following code: <code>ln -s path_to_where_you_installed_deepec/DeepProZyme/Rostlab</code>

```
|-- project_dir
       |-- **ref_genome**
              |-- host genome .fna file
       |-- **raw_data**
              |-- raw fastq files for paired end reads. Files named with the extensions **_1.fastq** and **_2.fastq**
       |--copied snakemake file from this GitHub repository: pixigems.smk
       |--copied configuration file from this GitHub repository: config_pixigems.yaml
       |-- **model**: symlink from DeepEC directory
       |-- **Rostlab**: symlin from DeepEC directory
```
After running the pipleline, a folder will be created for each sample. Within the sample folder will be directories containing results for result producing steps of the pipeline. For a full description of the directories see documentation/OutputDescriptions.md in this GitHub repository.

Raw data must be fastq files with the following format:
```    
    @HEADER
    SEQUENCE 
    +
    QUALITY
```
        
## Configuration File Modification
The file config_pixigems.yaml contains all of the hyperparameters for each tool in every step of the pipeline. All can be changed according to your desired output. The following changes must be made before running the pipeline:

1. Line 4: change the pixi workspace directory to point to your pixi workspace: your_path/pixigems.
2. Line 43: change the db path for Kraken2.
3. Line 84: change the db path for GTDB-tk to point to your database: GTDB_database/release.
4. Line 90: change the db path for bakta.
5. Line 96: specify where the script `run_deepectransformer.py` from DeepEC is stored.
6. This code was designed to run on a high performance cluster (HPC) with 192 threads. If you are running locally, or have less threads available please adjust every instance in the file accordingly.

## Running the Pipeline
1. Make sure you are in your working directory <code>cd your_path/project_dir</code>
3. Activate default pixi workspace <code>pixi shell -m your_path/pixigems</code>
4. Test that the file will run as expected (all desired rules) with a dry run

   <code>snakemake -np --profile your_path/snakemake -s pixigems.smk --configfile config_pixigems.yaml --latency 30</code>
   
6. If all expected rules run, change -np to -p to run the pipeline
7. You're done! Now just time to wait for the computations to be completed.

## Tips
- The actual code from each step of the pipeline can be seen in the file `pixigems.smk`
- You can run portions of the pipeline using the snakemake --until flag followed by the name of the desired rule
- We recommend to run Deepec and bakta in a specific node without sharing resources, as they tend to fail.

### Main Files
- pixi.toml: stored in the pixi workspace. Used for environment creation, defining tools, versions, and dependencies
- pixigems.smk: stored in the project directory. Contains the rules and shell code to be run by the pipeline
- config_pixigems.yaml: stored in the project directory. Contains hyperparameters for rules in pixigems.smk such as number of threads, time allowed for rule completion, and pathways to needed databases.

### Updating Tools
- When updating tools (done in the pixi.toml file), the rules which use the updated software in pixigems.smk may need to be updated.
- For example, if GTDBTK is updated to version <code>2.8.0.*</code> in the pixi.toml file (needed for using the 232 release), then in pixigems.smk file <code> run gtdbtk</code> shell command must be updated to remove <code> --skani_sketch_dir {params.mash_db}</code> since the option is deprecated in version 2.8.0. 

### FastQ format
- Expected 4 lines per read
- Line 3 of each 4 line block (beginning with +) should contain no characters after '+'. This is the expected format for BBDuk. If your fastq files have 3 lines you can use the following sed command
      <code>sed '3~4s/+.*/+/' input.fastq > output.fastq</code>

### Get Summary Information
Assuming you are in WORKING_DIR
1. Summarize raw data information, save file as stats_raw.txt in WORKING_DIR
   
    <code>seqkit stats raw_data/*.fastq -j 192 -G "-." -o stats_raw.txt</code>
    
2. Summarize the clean data information for each sample, save file as stats_clean.txt in WORKING_DIR. Replace <code>PATTERN</code> with a pattern that identifies all sample folders.
   
   <code>seqkit stats PATTERN*/clean/*.fastq -j 192 -G "-." -o stats_clean.txt</code>

3. Summarize the data after host filtering for each sample, save file as stats_host. Replace <code>PATTERN</code> with a pattern that identifies all sample folders.

   <code>seqkit stats PATTERN*/host_filter/*.fastq -j 192 -G "-." -o stats_host.txt</code>
