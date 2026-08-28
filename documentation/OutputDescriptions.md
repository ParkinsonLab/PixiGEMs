Here we describe the output files in each output directory. The files produced by each rule can also be found in the comments at the top of the pixigems.smk file.

Directories are presented in order of creation. SAMPLE corresponds to the base name of the inputted fastq files.

# SAMPLE/clean
- **SAMPLE_cleaned_1.fastq**, **SAMPLE_cleaned_2.fastq**: paired reads after adapter trimming, quality filtering, and removal of short reads with BBDuk.

- **SAMPLE_singletons_lq.fastq**: singleton reads obtained after cleaning paired-reads with BBDuk, note that this singletons are low quality.

- **SAMPLE_singletons.fastq**: singleton reads after adapter trimming, quality filtering, and removal of short reads with BBDuk.

- **SAMPLE_stats.txt**: output statistics file from BBDuk after raw paired end reads were used as input to produce all above files.

## raw_data_qc
- **SAMPLE_1_fastqc.html, SAMPLE_2_fastqc.html**: FastQC html reports for raw paired-end reads.

## cleaned_qc
- **SAMPLE_cleaned_1_fastqc.html, SAMPLE_2_fastqc.html, SAMPLE_singletons_fastqc.html**: All FastQC html reports for cleaned reads (paired and singleton reads).

# ref_genome
- **REF.fna**: Initial host reference genome supplied at start of pipeline by the user. Used to filter reads and remove host contaminants.

- **REF.1.bt2** - **REF.4.bt2**,  **REF.rev.1.bt2**, **REF.rev.2.bt2**: Bowtie2 index files produced from supplied *.fna file.

# SAMPLE/host_filter
- **SAMPLE.sam**: paired reads mapped against reference genome with Bowtie2.

- **SAMPLE_unmapped_1.fastq**, **SAMPLE_unmapped_2.fastq**: unmapped paired end reads from Bowtie2 (i.e. host filtered), outputted with samtools.

- **SAMPLE_singletons.sam**: singleton reads mapped against reference genome with Bowtie2.

- **SAMPLE_unmapped_s.fastq**: unmapped singletone reads from Bowtie2 (i.e. host filtered), outputted with samtools.

# SAMPLE/assembly

## mags
- **final.contigs.fa**: assembled contigs for cleaned paired-end and singleton reads with MEGAHIT.

- **final_contigs_new_header.fa**: assembled contigs from final.contigs.fa with headers modified so the binning tools use the same naming system.

## megahit
- intermediary files produced by MEGAHIT when assembling final contigs in SAMPLE/assembly/mags/final.contigs.fa (see MEGAHIT documentation for details).

# SAMPLE/binning

## coverage
- **SAMPLE_depth.txt**: computed contig coverage from sorted mapped bam files in `SAMPLE/binning/mapping` using <code>jgi_summarize_bam_contig_depths</code> from MetaBAT2.

- **SAMPLE_depth_maxbin.tsv**: Reformatted **SAMPLE_depth.txt** for MaxBin2.

### index
- **final_contigs_new_header.*.bt2**: Bowtie2 index files of assembled contigs.

### mapping
- **SAMPLE_coverage.bam**, **SAMPLE_coverage.sam**: mapped cleaned paired end reads against assembled contigs with Bowtie2.

- **SAMPLE_coverage_sorted.bam**, **SAMPLE_coverage_sorted.bam.bai**: sorted BAM file and its index (BAI) from **SAMPLE_coverage.bam** using samtools.

- **SAMPLE_coverage_s.bam**, **SAMPLE_coverage_s.sam**: mapped cleaned singleton reads against assembled contigs with Bowtie2.

- **SAMPLE_coverage_sorted_s.bam**,  **SAMPLE_coverage_sorted_s.bam.bai**: sorted BAM file and its index from **SAMPLE_coverage_s.bam** using samtools.

## metabat
- intermediary MetaBAT2 files

### SAMPLE_metabat_bins
- **bins.*.fa**: each fasta file represents a bin (MÀG), that contains all the contigs assigned to it by MetaBAT2.

## maxbin

### SAMPLE_maxbin_bins
- intermediary MaxBin2 files.

### SAMPLE_maxbin_only_bins
- **bins.*.fasta**: each fasta file represents a bin (MÀG), that contains all the contigs assigned to it by MaxBin2.

## concoct
- **SAMPLE_contigs_cut.bed**, **SAMPLE_contigs_cut.fa**: contigs chunk positions and contigs chunks from CONCOCT.

- **SAMPLE_concoct_coverage_table.tsv**: subcontig coverage table from CONCOCT.

### concoct_output
- intermediary files for CONCOCT binning (see concoct documentation for more detail).

### SAMPLE_concoct_bins
- ***.fa**: each fasta file represents a bin (MÀG), that contains all the contigs assigned to it by CONCOCT.

## metawrap/SAMPLE_metawrap_bins
- intermediary files and directories from metaWRAP.

### metarwap_A_B_bins
A = completeness cutoff indicated by user
B = contamination cutoff indicated by user

- **bin.*.fa**: each fasta file represents a bin (MÀG), obtained by metaWRAP after consolidating bins from MetaBAT2, MaxBin2 and CONCOCT.

# SAMPLE/quantification/SAMPLE_metawrap_quantification
- intermediary files and directories from metaWRAP `quant_bins`.
- **bin_abundance_table.tab**: from metawrap `quant_bins`, quantification of each MAG in TPM.

# SAMPLE/taxonomy
## kraken2
- **k2_output.txt**, **k2_report.txt**: taxonomy classification by Kraken2 on host filtered paired-end reads

- **k2_output_s.txt**, **k2_report_s.txt**: taxonomy classification by Kraken2 on host filtered cleaned singleton reads

## SAMPLE_gtdbtk
- intermediary files and directory from GTDB-tk.
- **gtdbtk.bac120.summary.tsv**: GTDB-tk classifications for each MAG (after meta wrap consolidation and refinement) for the sample.

# SAMPLE/final_bins
- intermediary files to generate the different tables present in this directory.
- **SAMPLE_abundance_taxonomy.tsv**: GTDB-tk output plus abundance information from metaWRAP.
- **SAMPLE_tax_abun_lrank.tsv**: same as table above plus information on the last taxonomic rank at which the MAGs were classified.
- **SAMPLE_rename.tsv**: file to rename the bins obtained with metaWRAP according to GTDB-tk classifications.
- **SAMPLE_taxa_bins/**: directory with all renamed bins from metaWRAP using GTDB-tk taxonomic classification.

# SAMPLE/annotation
- **bakta**: directory with the output from Bakta annotation. Each directory (in the format *rank*_*taxonomy*_bin_*number*) represents annotations for a single MAG and includes
*.embl, *.faa, *.ffn, *.fna, *.gbff, *.gbff3, *.hypotheticals.faa, *.hypotheticals.tsv, *.inference.tsv, *.json, *.log, *.png, *.svg, *.tsv, *.txt files.
- **deepec**: directory with enzyme predictions from deepectransformer. Inside each directory (in the format *rank*_*taxonomy*_bin_*number*) the output is stored in
**DeepECv2_result.txt**; intermediate files are found in **tmp** directory.

# SAMPLE/gapseq
- directories (in the format *rank*_*taxonomy*_bin_*number*) with gapseq output and intermediate files.
- **rank_taxonomy_bin_number/rank_taxonomy_bin_number.xml**: gapseq final model, ready to use for community simulations with BacArena.

# SAMPLE/benchmarks
In this directory benchmark files produced by Snakemake to keep track of times and memory usage per each step in the pipeline are stored. The directory structure follows the same
structure as the directory above. For instance benchmarks of the assembly step are found in **SAMPLE/benchmarks/assembly/**

# SAMPLE/logs
In this directory log files produced by each tool in each step in the pipeline are stored. The directory structure follows the same structure as the directory above. For instance,
log files of the assembly step are found in **SAMPLE/logs/assembly/**. These log files are essential for debugging.
