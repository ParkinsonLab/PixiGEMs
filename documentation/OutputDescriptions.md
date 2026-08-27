Here we describe the files in each output directory. The files produced by each rule can also be found in the comments at the top of the pixigems.smk file.

Directories are presented in order of creation. SAMPLE 

# SAMPLE/clean
- **SAMPLE_cleaned_1.fastq**, **SAMPLE_cleaned_2.fastq**: paired reads after adapter trimming, quality filtering, and removal of short reads with <code>bbduk</code>.

- **SAMPLE_singletons_lq.fastq**: singleton reads obtained after cleaning paired-reads with <code>bbduk</code>, note that this singletons are low quality.

- **SAMPLE_singletons.fastq**: singleton reads after adapter trimming, quality filtering, and removal of short reads with <code>bbduk</code>.

- **SAMPLE_stats.txt**: output statistics file from <code>bbduk</code> after raw paired end reads were used as input to produce all above files.

## raw_data_qc
- **SAMPLE_1_fastqc.html, SAMPLE_2_fastqc.html**: `fastqc` html reports for raw paired-end reads.

## cleaned_qc
- **SAMPLE_cleaned_1_fastqc.html, SAMPLE_2_fastqc.html, SAMPLE_singletons_fastqc.html**: All fastqc html reports for cleaned reads (paired and singleton reads).

# ref_genome
- **REF.fna**: Initial host reference genome supplied at start of pipeline by the user. Used to filter reads and remove host contaminants.

- **REF.1.bt2** - **REF.4.bt2**,  **REF.rev.1.bt2**, **REF.rev.2.bt2**: <code>bowtie2</code> index files produced from supplied *.fna file.

# SAMPLE/host_filter
- **SAMPLE.sam**: paired reads mapped against reference genome with <code>bowtie2</code>.

- **SAMPLE_unmapped_1.fastq**, **SAMPLE_unmapped_2.fastq**: unmapped paired end reads from <code>bowtie2</code> (i.e. host filtered), outputted with <code>samtools</code>.

- **SAMPLE_singletons.sam**: singleton reads mapped against reference genome with <code>bowtie2</code>.

- **SAMPLE_unmapped_s.fastq**: unmapped singletone reads from <code>bowtie2</code> (i.e. host filtered), outputted with <code>samtools</code>.

# SAMPLE/assembly

## mags
- **final.contigs.fa**: assembled contigs for cleaned paired-end and singleton reads with MEGAHIT.

- **final_contigs_new_header.fa**: assembled contigs from final.contigs.fa with headers modified so the binning tools use the same naming system.

## megahit
- intermediary files produced by MEGAHIT when assembling final contigs in SAMPLE/assembly/mags/final.contigs.fa (See MEGAHIT documentation for details).

# SAMPLE/binning

## coverage
- **SAMPLE_depth.txt**: computed contig coverage from sorted mapped bam files in `SAMPLE/binning/mapping` using <code>jgi_summarize_bam_contig_depths</code>. Used by MetaBAT2.

- **SAMPLE_depth_maxbin.tsv**: Reformatted **SAMPLE_depth.txt** for <code>maxbin2</code>.

### index
- **final_contigs_new_header.*.bt2**: <code>bowtie2</code> index files of assembled contigs.

### mapping
- **SAMPLE_coverage.bam**, **SAMPLE_coverage.sam**: mapped cleaned paired end reads against assembled contigs with <code>bowtie2</code>.

- **SAMPLE_coverage_sorted.bam**, **SAMPLE_coverage_sorted.bam.bai**: sorted BAM file and its index (BAI) from **SAMPLE_coverage.bam** using <code>samtools</code>.

- **SAMPLE_coverage_s.bam**, **SAMPLE_coverage_s.sam**: mapped cleaned singleton reads against assembled contigs with <code>bowtie2</code>.

- **SAMPLE_coverage_sorted_s.bam**,  **SAMPLE_coverage_sorted_s.bam.bai**: sorted BAM file and its index from **SAMPLE_coverage_s.bam** using <code>samtools</code>.

## metabat
- intermediary metabat files

### SAMPLE_metabat_bins
- **bins.*.fa**: each fasta file represents a bin (MÀG), that contains all the contigs assigned to it by <code>metabat</code>.

## maxbin

### SAMPLE_maxbin_bins
- intermediary maxbin files.

### SAMPLE_maxbin_only_bins
- **bins.*.fasta**: each fasta file represents a bin (MÀG), that contains all the contigs assigned to it by <code>maxbin</code>.

## concoct
- **SAMPLE_contigs_cut.bed**, **SAMPLE_contigs_cut.fa**: contigs chunk positions and contigs chunks from <code>concoct</code>.

- **SAMPLE_concoct_coverage_table.tsv**: subcontig coverage table from <code>concoct</code>.

### concoct_output
- intermediary files for <code>concoct</code> binning (see concoct documentation for more detail).

### SAMPLE_concoct_bins
- ***.fa**: each fasta file represents a bin (MÀG), that contains all the contigs assigned to it by <code>concoct</code>.

## metawrap/SAMPLE_metawrap_bins
- intermediary files and directories from metawrap.

### metarwap_A_B_bins
A = completeness cutoff indicated by user
B = contamination cutoff indicated by user

- **bin.*.fa**: each fasta file represents a bin (MÀG), obtained by <code>metawrap</code> after consolidating bins from <code>metabat</code>, <code>maxbin</code> and
<code>concoct</code>.

# SAMPLE/quantification/SAMPLE_metawrap_quantification
- **assembly.fa**: ?
- **bin_abundance_table.tab**: from <code>metawrap quant_bins</code>, quantification of each bin

## alignment_files
?

## assembly_index
?

## quant_files
?

# SAMPLE/taxonomy
## kraken2
- **k2_output.txt**, **k2_report.txt**: taxonomy classification by <code>kraken2</code> on cleaned paired-end reads

- **k2_output_s.txt**, **k2_report_s.txt**: taxonomy classification by <code>kraken2</code> on cleaned singleton reads

## SAMPLE_gtdbtk
- **gtdbtk.bac120.summary.tsv**: final GTDB-Tk classifications for each final metawrap bin for the sample
- **gtdbtk_abundance_summary.tsv**: the above file with abundances from **SAMPLE/quantification/SAMPLE_metawrap_quantification** included
- intermediary files


# SAMPLE/annotation

# SAMPLE/benchmarks


# SAMPLE/gapseq

# SAMPLE/logs

# SAMPLE/mergem
