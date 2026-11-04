# Snakefile

# August 27 2026
# Main snakefile to run PixiGEMs, a metagenomic pipeline to obtain GEMs from paired-end raw sequencing reads.

# Required inputs:
# Specified on PixiGEMs/README.md

# Required software (installed trough pixi with PixiGEMs/main/pixi/pixi.toml file):
# Default pixi workspace:
# fastqc, BBDuk, Bowtie2, samtools, MEGAHIT, MetaBAT2, MaxBin2, CONCOCT, gapseq, mergem
# metawrap environment: metaWRAP
# gtdbtk environment: GTDB-Tk
# bakta environment: bakta
# deepec environment: deepectransformer

# Running step order:
## Preprocessing:
# 1) quality_raw: run fastqc on raw reads.
    # Generated outputs: html quality files per pair (_1_fastqc.html)
# 1B) bowtie_index: create Bowtie2 index from reference genome.
    # Generated outputs: Bowtie2 index files (1.bt2, 2.bt2, 3.bt2, 4.bt2, rev.1.bt2, rev.2.bt2).
# 2) clean: trim adapters and low-quality reads, and remove short reads with BBDuk.
    # Generated outputs: cleaned paired reads (_cleaned_1.fastq) and singleton reads (_singletons_lq.fastq).
# 3) singletons_quality: trim adapters and low-quality reads, and remove short reads with BBDuk for singleton reads.
    # Generated outputs: cleaned singleton reads (singletons.fastq).
# 4) quality_clean: run fastqc on reads (paired and singletons) after cleaning with BBDuk
  # Generated outputs: html quality files per each pair and singeltons files (_fastqc.html)
# 4B) host_filter: map paired reads against a reference genome with Bowtie2.
    # Generated outputs: mapping file (.sam).
# 5) select_unmapped: select unmapped paired reads from Bowtie2 output with Samtools.
    # Generated outputs: unmapped paired reads (_unmapped_1.fastq and _unmapped_2.fastq).
# 4C) host_filter_s: map singletons against a reference genome with Bowtie2.
    # Generated outputs: mapping file for singletons (_singleton.sam).
# 5B) select_unmapped_s: select unmapped singleton reads from Bowtie2 output with Samtools.
    # Generated outputs: unmapped singleton reads (_unmapped_s.fastq).

## Taxonomic classification I (on reads)
# 6) kraken: classify cleaned paired reads with Kraken2
    # Generated outputs: Kraken2 output (k2_output.txt) and report files (k2_report.txt) for paired reads.
# 6B) kraken_s: classify singleton reads with Kraken2
    # Generated outputs: Kraken2 output (k2_output_s.txt) and report files (k2_report_s.txt) for singleton reads.

## Assembly:
# 7) assembly: assemble paired and singleton reads that passed quality filters with MEGAHIT.
    # Generated outputs: assembled contigs (final.contigs.fa).
# 8) new_header: modify contig headers to only have a single word. This ensures that all binning tools share the same 
# contig names.
    # Generated outputs: assembled contigs with modified headers (final_contigs_new_header.fa).

## Binning:
### Mapping back to estimate coverage
# 9) index_contigs: create Bowtie2 index of assembled contigs.
    # Generated outputs: Bowtie2 index files of assembled contigs (1.bt2, 2.bt2, 3.bt2, 4.bt2, rev.1.bt2, rev.2.bt2).
# 10) coverage_mapping: map quality-filtered paired reads against assembled contigs with Bowtie2.
    # Generated outputs: mapping file (_coverage.sam).
# 11) coverage_sort: convert Bowtie2 SAM output to sorted BAM file and index it with Samtools.
    # Generated outputs: sorted BAM file (_coverage_sorted.bam) and its index (_coverage_sorted.bam.bai).
# 10B) coverage_mapping_s: map quality-filtered singleton reads against assembled contigs with Bowtie2.
    # Generated outputs: mapping file for singletons (_coverage_s.sam).
# 11B) coverage_sort_s: convert Bowtie2 SAM output to sorted BAM file and index it with Samtools.
    # Generated outputs: sorted BAM file for singletons (_coverage_sorted_s.bam) and its index 
    # (_coverage_sorted_s.bam.bai).

### MetaBAT2
# 12) metabat_coverage: calculate contig coverage from sorted BAM files.
    # Generated outputs: contig coverage file (_depth.txt).
# 13) metabat: bin contigs with MetaBAT2.
    # Generated outputs: folder with MetaBAT2 bins (_metabat_output).
# 14) metabat_new_header:
    # Generated outputs: folder with MetaBAT2 bins with new fasta headers to make them compatible with the rest 
    # of the binning tools (_metabat_bins)

### MaxBin2
# 13B) depth_maxbin_format: format MetaBAT2 contig coverage for MaxBin2.
    # Generated outputs: formatted contig coverage file for MaxBin2 (_depth_maxbin.tsv).
# 14B) maxbin: bin contigs with MaxBin2.
    # Generated outputs: folder with MaxBin2 bins (_maxbin_only_bins).

### CONCOCT
# 12B) concoct_cut: cut contigs into 10kb chunks for CONCOCT.
    # Generated outputs: bed file with contig chunks positions (_contigs_cut.bed) and fasta file with contig chunks 
    # (_contigs_cut.fa).
# 13C) concoct_coverage: calculate subcontig coverage for CONCOCT.
    # Generated outputs: subcontig coverage table for CONCOCT (_concoct_coverage_table.tsv).
# 14C) concoct: bin contig chunks with CONCOCT.
    # Generated outputs: contig chunks per cluster (clustering_gt1000.csv).
# 15) concoct_merge: merge contig chunks back into original contigs.
    # Generated outputs: merged contig chunks per cluster (clustering_merged.csv).
# 16) concoct_bins: generate bins from merged clusters.
    # Generated outputs: folder with CONCOCT bins (_concoct_bins).

# 17) metawrap: refine, dereplicate and consolidate bins from MetaBAT2, MaxBin2, and CONCOCT with metaWRAP.
    # Generated outputs: folder with refined metaWRAP bins (_metawrap_{completeness threshold}_{contamination threshold}_bins).

## Taxonomy II (on MAGs):
# 18) gtdbtk: classify metaWRAP bins with GTDB-Tk.
    # Generated outputs: GTDB-Tk classification file (gtdbtk.bac120.summary.tsv).

## Quantification:
# 19) quantification: quantify abundance of metaWRAP bins with Salmon (within metaWRAP).
    # Generated outputs: bin abundance table (bin_abundance_table.tab).
# 20) add_abundance: add abundance information to GTDB-Tk taxonomy file.
    # Generated outputs: GTDB-Tk table with abundance (_abundance_taxonomy.tsv)
# 21) add_bin_rank: add last taxonomic rank and rename bins to GTDB-Tk taxonomy file.
    # Generated outputs: above table with last taxonomic rank (_abundance_taxonomy_rank.tsv).
# 22) final_bins: sort bins according to abundance, prepare file to rename them with GTDB-Tk taxonomy.
    # Generated outputs: table with bins sorted according to abundance (_final_bins.tsv) and file with names to 
    # rename bins (_rename.tsv).
# 23) rename_bins: rename bins corresponding to their GTDB-tk taxonomy.
    # Generated outputs: folder with renamed bins (_taxa_bins/).
# 24) aggregate: checkpoint rule to determine which MAGs will be used for GEM reconstruction.

## Annotation:
# 25) bakta: annotate MAGs with bakta.
  # Generated outputs: directory with bakta annotations (bakta/{bac}), including 
  # protein sequences (bakta/{bac}/{bac}.faa).
# 26) deepec: predict enzymes with deepectransformer from protein sequences.
  # Generated outputs: list of predicted enzymes (DeepECv2_result.txt).

## GEM reconstruction:
# 25B) gapseq_pathway: predict metabolic pathways and reactions with gapseq.
    # Generated outputs: gapseq pathways and reactions files (-all-Pathways.tbl and -all-Reactions.tbl).
# 25C) gapseq_transport: predict transport reactions with gapseq.
    # Generated outputs: gapseq transport reactions file (-Transporter.tbl).
# 26B) gapseq_draft: draft model reconstruct with gapseq.
    # Generated outputs: gapseq draft model (draft.RDS).
# 27) gapseq_medium: predict growth medium with gapseq.
    # Generated outputs: gapseq predicted medium file (-medium.csv).
# 28) gapseq_gapfill: gap-fill draft model with gapseq.
    # Generated outputs: (final) gapseq gap-filled model (.xml).

# Running example:
# pixi shell -m {params.pixi_workspace}
# snakemake -np --profile /PixiGEMs/snakemake_profile -s pixigems.smk 
# --configfile config_pixigems.yaml --latency-wait 30

configfile: "config_pixigems.yaml"

def get_ids():
    IDs,pairs = glob_wildcards("raw_data/{IDS}_{pair}.fastq")
    return set(IDs)

rule all:
    input:
        expand("{IDS}/aggregate.txt", IDS=get_ids()),
        expand("{IDS}/aggregate_annotations.txt", IDS=get_ids()),
        "raw_quality.txt",
        "cleaned_quality.txt",
        "kraken2_reports.txt"

rule quality_raw:
    input:
        pair1="raw_data/{IDS}_1.fastq",
        pair2="raw_data/{IDS}_2.fastq"
    output:
        fastq_dir = directory("{IDS}/clean/raw_data_qc"),
        pair1_html = "{IDS}/clean/raw_data_qc/{IDS}_1_fastqc.html",
        pair2_html = "{IDS}/clean/raw_data_qc/{IDS}_2_fastqc.html"
    params:
        threads = config["fastqc"]["threads"]
    resources:
        runtime = config["fastqc"]["time"]
    log:
        out = "{IDS}/logs/clean/raw_data_qc/{IDS}_quality_raw.out",
        err = "{IDS}/logs/clean/raw_data_qc/{IDS}_quality_raw.err"
    benchmark:
        "{IDS}/benchmarks/clean/raw_data_qc/{IDS}_quality_raw.txt"
    shell:
        '''
        mkdir -p {output.fastq_dir}
        fastqc {input.pair1} {input.pair2} --threads {params.threads} --outdir {output.fastq_dir} 1> {log.out} \
        2> {log.err}
        '''

rule all_quality_raw:
    localrule: True
    input:
        expand("{IDS}/clean/raw_data_qc/{IDS}_1_fastqc.html", IDS=get_ids()),
        expand("{IDS}/clean/raw_data_qc/{IDS}_2_fastqc.html", IDS=get_ids())
    output:
        "raw_quality.txt"
    shell:
        '''
        ls {input} > {output} 
        '''

rule clean:
    input:
        pair1="raw_data/{IDS}_1.fastq",
        pair2="raw_data/{IDS}_2.fastq"
    output:
        out="{IDS}/clean/{IDS}_cleaned_1.fastq",
        out2="{IDS}/clean/{IDS}_cleaned_2.fastq",
        outs="{IDS}/clean/{IDS}_singletons_lq.fastq",
        stats="{IDS}/clean/{IDS}_stats.txt"
    params:
        ref = config["bbduk"]["ref"],
        k = config["bbduk"]["k"],
        hdist = config["bbduk"]["hdist"],
        threads = config["bbduk"]["threads"],
        mink = config["bbduk"]["mink"],
        trimq = config["bbduk"]["trimq"],
        minlen = config["bbduk"]["minlen"],
        maq = config["bbduk"]["maq"],
        trimpolyg = config["bbduk"]["trimpolyg"]
    resources:
        runtime = config["bbduk"]["time"]
    log:
        out = "{IDS}/logs/clean/{IDS}_clean.out",
        err = "{IDS}/logs/clean/{IDS}_clean.err"
    benchmark:
        "{IDS}/benchmarks/clean/{IDS}_clean.txt"
    shell:
        '''
        bbduk.sh in={input.pair1} in2={input.pair2} ref={params.ref} out={output.out} out2={output.out2} \
        outs={output.outs} stats={output.stats} k={params.k} hdist={params.hdist} t={params.threads} ktrim=r \
        mink={params.mink} qtrim=rl trimq={params.trimq} minlength={params.minlen} maq={params.maq} \
        trimpolyg={params.trimpolyg} tbo 1> {log.out} 2> {log.err}
        '''

rule singletons_quality:
    input:
        "{IDS}/clean/{IDS}_singletons_lq.fastq"
    output:
        out="{IDS}/clean/{IDS}_singletons.fastq"
    params:
        threads = config["bbduk"]["threads"],
        trimq = config["bbduk"]["trimq"],
        minlen = config["bbduk"]["minlen"],
        maq = config["bbduk"]["maq"]
    resources:
        runtime = config["bbduk"]["time"]
    log:
        out = "{IDS}/logs/clean/{IDS}_clean.out",
        err = "{IDS}/logs/clean/{IDS}_clean.err"
    benchmark:
        "{IDS}/benchmarks/clean/{IDS}_clean.txt"
    shell:
        '''
        bbduk.sh in={input} out={output.out} t={params.threads} qtrim=rl trimq={params.trimq} \
        minlength={params.minlen} maq={params.maq} 1> {log.out} 2> {log.err}
        '''

rule quality_clean:
    input:
        pair1="{IDS}/clean/{IDS}_cleaned_1.fastq",
        pair2="{IDS}/clean/{IDS}_cleaned_2.fastq",
        singletons="{IDS}/clean/{IDS}_singletons.fastq"
    output:
        fastq_dir = directory("{IDS}/clean/cleaned_qc"),
        pair1_html = "{IDS}/clean/cleaned_qc/{IDS}_cleaned_1_fastqc.html",
        pair2_html = "{IDS}/clean/cleaned_qc/{IDS}_cleaned_2_fastqc.html",
        singletons_html = "{IDS}/clean/cleaned_qc/{IDS}_singletons_fastqc.html"
    params:
        threads = config["fastqc"]["threads"]
    resources:
        runtime = config["fastqc"]["time"]
    log:
        out = "{IDS}/logs/clean/cleaned_qc/{IDS}_quality_clean.out",
        err = "{IDS}/logs/clean/cleaned_qc/{IDS}_quality_clean.err"
    benchmark:
        "{IDS}/benchmarks/clean/cleaned_qc/{IDS}_quality_clean.txt"
    shell:
        '''
        mkdir -p {output.fastq_dir}
        fastqc {input.pair1} {input.pair2} {input.singletons} --threads {params.threads} --outdir {output.fastq_dir} \
        1> {log.out} 2> {log.err}
        '''

rule all_quality_clean:
    localrule: True
    input:
        expand("{IDS}/clean/cleaned_qc/{IDS}_cleaned_1_fastqc.html", IDS=get_ids()),
        expand("{IDS}/clean/cleaned_qc/{IDS}_cleaned_2_fastqc.html", IDS=get_ids()),
        expand("{IDS}/clean/cleaned_qc/{IDS}_singletons_fastqc.html", IDS=get_ids())
    output:
        "cleaned_quality.txt"
    shell:
        '''
        ls {input} > {output} 
        '''

def get_ref():
    ref, = glob_wildcards("ref_genome/{ref}.fna")
    return ref[0]

FORMATS = ["1.bt2", "2.bt2", "3.bt2", "4.bt2", "rev.1.bt2", "rev.2.bt2"]

rule bowtie_index:
    input:
        expand("ref_genome/{genome}.fna", genome=get_ref())
    output:
        expand("ref_genome/{genome}.{ext}", genome=get_ref(), ext=FORMATS)
    params:
        threads = config["bowtie_index"]["threads"],
        basename = expand("ref_genome/{genome}", genome=get_ref())
    resources:
        runtime = config["bowtie_index"]["time"]
    log:
        out = "logs/bowtie_index/bowtie_index.out",
        err = "logs/bowtie_index/bowtie_index.err"
    benchmark:
        "benchmarks/bowtie_index/bowtie_index.txt"
    shell:
        '''
        bowtie2-build --threads {params.threads} {input} {params.basename} 1> {log.out} 2> {log.err}
        '''

rule host_filter:
    input:
        pair1="{IDS}/clean/{IDS}_cleaned_1.fastq",
        pair2="{IDS}/clean/{IDS}_cleaned_2.fastq",
        index = expand("ref_genome/{genome}.{ext}", genome=get_ref(), ext=FORMATS)
    output:
        "{IDS}/host_filter/{IDS}.sam"
    params:
        threads = config["bowtie2"]["threads"],
        basename = expand("ref_genome/{genome}", genome=get_ref())
    resources:
        runtime = config["bowtie2"]["time"]
    log:
        out = "{IDS}/logs/host_filter/{IDS}_bowtie2.out",
        err = "{IDS}/logs/host_filter/{IDS}_bowtie2.err"
    benchmark:
        "{IDS}/benchmarks/host_filter/{IDS}_bowtie2.txt"
    shell:
        '''
        bowtie2 -q -x {params.basename} -1 {input.pair1} -2 {input.pair2} -S {output} -p {params.threads} \
        1> {log.out} 2> {log.err}
        '''

rule select_unmapped:
    input:
        "{IDS}/host_filter/{IDS}.sam"
    output:
        pair1="{IDS}/host_filter/{IDS}_unmapped_1.fastq",
        pair2="{IDS}/host_filter/{IDS}_unmapped_2.fastq"
    params:
        threads = config["samtools"]["threads"]
    resources:
        runtime = config["samtools"]["time"]
    log:
        out = "{IDS}/logs/host_filter/{IDS}_select_unmapped.out",
        err = "{IDS}/logs/host_filter/{IDS}_select_unmapped.err"
    benchmark:
        "{IDS}/benchmarks/host_filter/{IDS}_select_unmapped.txt"
    shell:
        '''
        samtools fastq -1 {output.pair1} -2 {output.pair2} -f 12 -@ {params.threads} {input} 1> {log.out} 2> {log.err}
        '''

rule host_filter_s:
    input:
        singleton="{IDS}/clean/{IDS}_singletons.fastq",
        index = expand("ref_genome/{genome}.{ext}", genome=get_ref(), ext=FORMATS)
    output:
        "{IDS}/host_filter/{IDS}_singleton.sam"
    params:
        threads = config["bowtie2"]["threads"],
        basename = expand("ref_genome/{genome}", genome=get_ref())
    resources:
        runtime = config["bowtie2"]["time"]
    log:
        out = "{IDS}/logs/host_filter/{IDS}_singleton.out",
        err = "{IDS}/logs/host_filter/{IDS}_singleton.err"
    benchmark:
        "{IDS}/benchmarks/host_filter/{IDS}_singleton.txt"
    shell:
        '''
        bowtie2 -p {params.threads} -x {params.basename} -U {input.singleton} -S {output} \
        1> {log.out} 2> {log.err}
        '''

rule select_unmapped_s:
    input:
        "{IDS}/host_filter/{IDS}_singleton.sam"
    output:
        "{IDS}/host_filter/{IDS}_unmapped_s.fastq"
    params:
        threads = config["samtools"]["threads"]
    resources:
        runtime = config["samtools"]["time"]
    log:
        out = "{IDS}/logs/host_filter/{IDS}_select_unmapped_s.out",
        err = "{IDS}/logs/host_filter/{IDS}_select_unmapped_s.err"
    benchmark:
        "{IDS}/benchmarks/host_filter/{IDS}_select_unmapped_s.txt"
    shell:
        '''
        samtools fastq -f 4 -@ {params.threads} {input} > {output} 2> {log.err}
        '''

rule kraken2:
    input:
        pair1="{IDS}/host_filter/{IDS}_unmapped_1.fastq",
        pair2="{IDS}/host_filter/{IDS}_unmapped_2.fastq"
    output:
        k2out="{IDS}/taxonomy/kraken2/k2_output.txt",
        report="{IDS}/taxonomy/kraken2/k2_report.txt"
    resources:
        runtime = config["kraken2"]["time"]
    params:
        threads = config["kraken2"]["threads"],
        kraken_db = config["kraken2"]["kraken_db"],
        conf = config["kraken2"]["confidence"],
        mem_map = config["kraken2"]["memory_mapping"]
    log:
        out = "{IDS}/logs/taxonomy/kraken2/{IDS}_kraken2.out",
        err = "{IDS}/logs/taxonomy/kraken2/{IDS}_kraken2.err"
    benchmark:
        "{IDS}/benchmarks/taxonomy/kraken2/{IDS}_kraken2.txt"
    shell:
        '''
        k2 classify --db {params.kraken_db} --threads {params.threads} --output {output.k2out} \
        --confidence {params.conf} --report {output.report} --report-zero-counts {params.mem_map} \
        --paired {input.pair1} {input.pair2} 1> {log.out} 2> {log.err}
        '''

rule kraken2_s:
    input:
        "{IDS}/host_filter/{IDS}_unmapped_s.fastq"
    output:
        k2out="{IDS}/taxonomy/kraken2/k2_output_s.txt",
        report="{IDS}/taxonomy/kraken2/k2_report_s.txt"
    resources:
        runtime = config["kraken2"]["time"]
    params:
        threads = config["kraken2"]["threads"],
        kraken_db = config["kraken2"]["kraken_db"],
        conf = config["kraken2"]["confidence"],
        mem_map = config["kraken2"]["memory_mapping"]
    log:
        out = "{IDS}/logs/taxonomy/kraken2/{IDS}_kraken2_s.out",
        err = "{IDS}/logs/taxonomy/kraken2/{IDS}_kraken2_s.err"
    benchmark:
        "{IDS}/benchmarks/taxonomy/kraken2/{IDS}_kraken2_s.txt"
    shell:
        '''
        k2 classify --db {params.kraken_db} --threads {params.threads} --output {output.k2out} \
        --confidence {params.conf} --report {output.report} \
        --report-zero-counts {params.mem_map} {input} 1> {log.out} 2> {log.err}
        '''

rule all_kraken2:
    localrule: True
    input:
        expand("{IDS}/taxonomy/kraken2/k2_report.txt", IDS=get_ids()),
        expand("{IDS}/taxonomy/kraken2/k2_report_s.txt", IDS=get_ids())
    output:
        "kraken2_reports.txt"
    shell:
        '''
        ls {input} > {output} 
        ''' 

rule assembly:
    input:
        pair1="{IDS}/host_filter/{IDS}_unmapped_1.fastq",
        pair2="{IDS}/host_filter/{IDS}_unmapped_2.fastq",
        singletons="{IDS}/host_filter/{IDS}_unmapped_s.fastq"
    output:
        temp("{IDS}/assembly/mags/final.contigs.fa")
    resources:
        runtime = config["megahit"]["time"]
    params:
        contig_l = config["megahit"]["contig_l"],
        basename = "{IDS}/assembly/megahit",
        threads = config["megahit"]["threads"]
    log:
        out = "{IDS}/logs/assembly/{IDS}_megahit.out",
        err = "{IDS}/logs/assembly/{IDS}_megahit.err"
    benchmark:
        "{IDS}/benchmarks/assembly/{IDS}_megahit.txt"
    shell:
        '''
        if [ -d {params.basename} ]; then
            rm -rf {params.basename}
        fi
        megahit -1 {input.pair1} -2 {input.pair2} -r {input.singletons} -o {params.basename} \
        --min-contig-len {params.contig_l} -t {params.threads} 1> {log.out} 2> {log.err};
        mv {params.basename}/final.contigs.fa {output} 1>> {log.out} 2>> {log.err}
        '''

rule new_header:
    localrule: True
    input:
        "{IDS}/assembly/mags/final.contigs.fa"
    output:
        "{IDS}/assembly/mags/final_contigs_new_header.fa"
    log:
        out = "{IDS}/logs/assembly/{IDS}_new_header.out",
        err = "{IDS}/logs/assembly/{IDS}_new_header.err"
    benchmark:
        "{IDS}/benchmarks/assembly/{IDS}_new_header.txt"
    shell:
        '''
        sed 's/\\(>k[0-9]\\+_[0-9]\\+\\).\\+/\\1/g' {input} > {output} 2> {log.err}
        '''

rule index_contigs:
    input:
        "{IDS}/assembly/mags/final_contigs_new_header.fa"
    output:
        multiext("{IDS}/binning/coverage/index/final_contigs_new_header", 
        ".1.bt2", ".2.bt2", ".3.bt2", ".4.bt2", ".rev.1.bt2", ".rev.2.bt2")
    params:
        threads = config["bowtie_index"]["threads"],
        basename = "{IDS}/binning/coverage/index/final_contigs_new_header"
    resources:
        runtime = config["bowtie_index"]["time"]
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_index_contigs.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_index_contigs.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_index_contigs.txt"
    shell:
        '''
        bowtie2-build --threads {params.threads} {input} {params.basename} 1> {log.out} 2> {log.err}
        '''

rule coverage_mapping:
    input:
        pair1="{IDS}/host_filter/{IDS}_unmapped_1.fastq",
        pair2="{IDS}/host_filter/{IDS}_unmapped_2.fastq",
        index=multiext("{IDS}/binning/coverage/index/final_contigs_new_header", 
        ".1.bt2", ".2.bt2", ".3.bt2", ".4.bt2", ".rev.1.bt2", ".rev.2.bt2")
    output:
        temp("{IDS}/binning/coverage/mapping/{IDS}_coverage.sam")
    params:
        threads = config["bowtie2"]["threads"],
        basename = "{IDS}/binning/coverage/index/final_contigs_new_header"
    resources:
        runtime = config["bowtie2"]["time"]
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_coverage_mapping.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_coverage_mapping.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_coverage_mapping.txt"
    shell:
        '''
        bowtie2 -q -x {params.basename} -1 {input.pair1} -2 {input.pair2} -S {output} -p {params.threads} \
        1> {log.out} 2> {log.err}
        '''

rule coverage_sort:
    input:
        "{IDS}/binning/coverage/mapping/{IDS}_coverage.sam"
    output:
        bam=temp("{IDS}/binning/coverage/mapping/{IDS}_coverage.bam"),
        sorted="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted.bam",
        index="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted.bam.bai"
    params:
        threads = config["samtools"]["threads"]
    resources:
        runtime = config["samtools"]["time"]
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_coverage_sort.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_coverage_sort.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_coverage_sort.txt"
    shell:
        '''
        samtools view -bS {input} --threads {params.threads} > {output.bam} 2> {log.err};
        samtools sort {output.bam} -o {output.sorted} -@ {params.threads} 2>> {log.err};
        samtools index {output.sorted} -@ {params.threads} 2>> {log.err}
        '''

rule coverage_mapping_s:
    input:
        singleton="{IDS}/host_filter/{IDS}_unmapped_s.fastq",
        index=multiext("{IDS}/binning/coverage/index/final_contigs_new_header", 
        ".1.bt2", ".2.bt2", ".3.bt2", ".4.bt2", ".rev.1.bt2", ".rev.2.bt2")
    output:
        temp("{IDS}/binning/coverage/mapping/{IDS}_coverage_s.sam")
    params:
        threads = config["bowtie2"]["threads"],
        basename = "{IDS}/binning/coverage/index/final_contigs_new_header"
    resources:
        runtime = config["bowtie2"]["time"]
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_coverage_mapping_s.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_coverage_mapping_s.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_coverage_mapping_s.txt"
    shell:
        '''
        bowtie2 -q -x {params.basename} -U {input.singleton} -S {output} -p {params.threads} 1> {log.out} 2> {log.err}
        '''

rule coverage_sort_s:
    input:
        "{IDS}/binning/coverage/mapping/{IDS}_coverage_s.sam"
    output:
        bam=temp("{IDS}/binning/coverage/mapping/{IDS}_coverage_s.bam"),
        sorted="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted_s.bam",
        index="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted_s.bam.bai"
    params:
        threads = config["samtools"]["threads"]
    resources:
        runtime = config["samtools"]["time"]
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_coverage_sort_s.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_coverage_sort_s.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_coverage_sort_s.txt"
    shell:
        '''
        samtools view -bS {input} --threads {params.threads} > {output.bam} 2> {log.err};
        samtools sort {output.bam} -o {output.sorted} -@ {params.threads} 2>> {log.err};
        samtools index {output.sorted} -@ {params.threads} 2>> {log.err}
        '''

rule metabat_coverage:
    localrule: True
    input:
        paired="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted.bam",
        singleton="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted_s.bam"
    output:
        "{IDS}/binning/coverage/{IDS}_depth.txt"
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_metabat_coverage.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_metabat_coverage.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_metabat_coverage.txt"
    shell:
        '''
        jgi_summarize_bam_contig_depths --outputDepth {output} {input.paired} {input.singleton} 1> {log.out} \
        2> {log.err}
        '''

rule metabat:
    input:
        contigs="{IDS}/assembly/mags/final_contigs_new_header.fa",
        depth="{IDS}/binning/coverage/{IDS}_depth.txt"
    output:
        bininfo= "{IDS}/binning/metabat/metabat_output/bins.BinInfo.txt",
        binsmember = "{IDS}/binning/metabat/metabat_output/bins.BinMembers.txt"
    params:
        threads = config["metabat"]["threads"],
        basename = "{IDS}/binning/metabat/metabat_output/bins"
    resources:
        runtime = config["metabat"]["time"]
    log:
        out = "{IDS}/logs/binning/metabat/{IDS}_metabat.out",
        err = "{IDS}/logs/binning/metabat/{IDS}_metabat.err"
    benchmark:
        "{IDS}/benchmarks/binning/metabat/{IDS}_metabat.txt"
    shell:
        '''
        metabat2 -i {input.contigs} -a {input.depth} -o {params.basename} -t {params.threads} 1> {log.out} 2> {log.err}
        '''

rule metabat_new_header:
    localrule: True
    input:
        bininfo= "{IDS}/binning/metabat/metabat_output/bins.BinInfo.txt",
        binsmember = "{IDS}/binning/metabat/metabat_output/bins.BinMembers.txt"
    output:
        dir = directory("{IDS}/binning/metabat/{IDS}_metabat_bins"),
        headers = "{IDS}/binning/metabat/old_headers.txt",
        BinInfo = "{IDS}/binning/metabat/bins.BinInfo.txt",
        BinMembers = "{IDS}/binning/metabat/bins.BinMembers.txt"
    params:
        path2out = "{IDS}/binning/metabat/{IDS}_metabat_bins",
        path2bins = "{IDS}/binning/metabat/metabat_output",
        path2metabat ="{IDS}/binning/metabat"
    log:
        out = "{IDS}/logs/binning/metabat/{IDS}_metabat_new_header.out",
        err = "{IDS}/logs/binning/metabat/{IDS}_metabat_new_header.err"
    benchmark:
        "{IDS}/benchmarks/binning/metabat/{IDS}_metabat_new_header.txt"
    shell:
        '''
        mkdir {output.dir} 2> {log.err};
        grep '>' {params.path2bins}/*.fa > {params.path2metabat}/old_headers.txt 2>> {log.err};
        mv {input.bininfo} {output.BinInfo} 2>> {log.err};
        mv {input.binsmember} {output.BinMembers} 2>> {log.err};
        for bin in {params.path2bins}/*.fa; do
	        sed 's/\\(>k[0-9]\\+_[0-9]\\+\\).\\+/\\1/g' $bin > {params.path2out}/${{bin##*/}} 2>> {log.err};
        done
        rm -rf {params.path2bins} 2>> {log.err}
        '''

rule depth_maxbin_format:
    localrule: True
    input:
        "{IDS}/binning/coverage/{IDS}_depth.txt"
    output:
        "{IDS}/binning/coverage/{IDS}_depth_maxbin.tsv"
    log:
        out = "{IDS}/logs/binning/coverage/{IDS}_depth_maxbin.out",
        err = "{IDS}/logs/binning/coverage/{IDS}_depth_maxbin.err"
    benchmark:
        "{IDS}/benchmarks/binning/coverage/{IDS}_depth_maxbin.txt"
    shell:
        '''
        awk '{{if(NR!=1) print $1"\\t"$3}}' {input} > {output} 2> {log.err}
        '''

rule maxbin:
    input:
        contigs="{IDS}/assembly/mags/final_contigs_new_header.fa",
        depth="{IDS}/binning/coverage/{IDS}_depth_maxbin.tsv"
    output:
        complete=directory("{IDS}/binning/maxbin/{IDS}_maxbin_bins"),
        bins=directory("{IDS}/binning/maxbin/{IDS}_maxbin_only_bins")
    params:
        threads = config["maxbin"]["threads"],
        basename = "{IDS}/binning/maxbin/{IDS}_maxbin_bins/bins"
    resources:
        runtime = config["maxbin"]["time"]
    log:
        out = "{IDS}/logs/binning/maxbin/{IDS}_maxbin.out",
        err = "{IDS}/logs/binning/maxbin/{IDS}_maxbin.err"
    benchmark:
        "{IDS}/benchmarks/binning/maxbin/{IDS}_maxbin.txt"
    shell:
        '''
        mkdir {output.complete} 1> {log.out} 2> {log.err};
        run_MaxBin.pl -contig {input.contigs} -abund {input.depth} -out {params.basename} -thread {params.threads} \
        1>> {log.out} 2>> {log.err};
        mkdir {output.bins} 1>> {log.out} 2>> {log.err};
        mv {output.complete}/*.fasta {output.bins} 1>> {log.out} 2>> {log.err};
        '''

rule concoct_cut:
    localrule: True
    input:
        "{IDS}/assembly/mags/final_contigs_new_header.fa"
    output:
        bed="{IDS}/binning/concoct/{IDS}_contigs_cut.bed",
        fa="{IDS}/binning/concoct/{IDS}_contigs_cut.fa"
    params:
        chunk= config["concoct_cut"]["chunk"],
        overlap = config["concoct_cut"]["overlap"]
    log:
        err = "{IDS}/logs/binning/concoct/{IDS}_concoct_cut.err"
    benchmark:
        "{IDS}/benchmarks/binning/concoct/{IDS}_concoct_cut.txt"
    shell:
        '''
        cut_up_fasta.py {input} -c {params.chunk} -o {params.overlap} --merge_last -b {output.bed} > {output.fa} \
        2> {log.err}
        '''

rule concoct_coverage:
    localrule: True
    input:
        bed="{IDS}/binning/concoct/{IDS}_contigs_cut.bed",
        bam="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted.bam",
        bami="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted.bam.bai",
        bam_s="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted_s.bam",
        bami_s="{IDS}/binning/coverage/mapping/{IDS}_coverage_sorted_s.bam.bai"
    output:
        "{IDS}/binning/concoct/{IDS}_concoct_coverage_table.tsv"
    log:
        err = "{IDS}/logs/binning/concoct/{IDS}_concoct_coverage.err"
    benchmark:
        "{IDS}/benchmarks/binning/concoct/{IDS}_concoct_coverage.txt"
    shell:
        '''
        concoct_coverage_table.py {input.bed} {input.bam} {input.bam_s} > {output} 2> {log.err}
        '''

rule concoct:
    input:
        chunks="{IDS}/binning/concoct/{IDS}_contigs_cut.fa",
        coverage="{IDS}/binning/concoct/{IDS}_concoct_coverage_table.tsv"
    output:
        "{IDS}/binning/concoct/concoct_output/clustering_gt1000.csv"
    params:
        threads = config["concoct"]["threads"],
        basename = "{IDS}/binning/concoct/concoct_output/"
    resources:
        runtime = config["concoct"]["time"]
    log:
        out = "{IDS}/logs/binning/concoct/{IDS}_concoct.out",
        err = "{IDS}/logs/binning/concoct/{IDS}_concoct.err"
    benchmark:
        "{IDS}/benchmarks/binning/concoct/{IDS}_concoct.txt"
    shell:
        '''
        concoct --composition_file {input.chunks} --coverage_file {input.coverage} -b {params.basename} \
        -t {params.threads} 1> {log.out} 2> {log.err}
        '''

rule concoct_merge:
    localrule: True
    input:
        "{IDS}/binning/concoct/concoct_output/clustering_gt1000.csv"
    output:
        "{IDS}/binning/concoct/concoct_output/clustering_merged.csv"
    log:
        err = "{IDS}/logs/binning/concoct/{IDS}_concoct_merge.err"
    benchmark:
        "{IDS}/benchmarks/binning/concoct/{IDS}_concoct_merge.txt"
    shell:
        '''
        merge_cutup_clustering.py {input} > {output} 2> {log.err}
        '''

rule concoct_bins:
    localrule: True
    input:
        contigs="{IDS}/assembly/mags/final_contigs_new_header.fa",
        clusters="{IDS}/binning/concoct/concoct_output/clustering_merged.csv"
    output:
        directory("{IDS}/binning/concoct/{IDS}_concoct_bins")
    log:
        out = "{IDS}/logs/binning/concoct/{IDS}_concoct_bins.out",
        err = "{IDS}/logs/binning/concoct/{IDS}_concoct_bins.err"
    benchmark:
        "{IDS}/benchmarks/binning/concoct/{IDS}_concoct_bins.txt"
    shell:
        '''
        mkdir {output} 1> {log.out} 2> {log.err};
        extract_fasta_bins.py {input.contigs} {input.clusters} --output_path {output} 1>> {log.out} 2>> {log.err}
        '''

rule metawrap:
    input:
        concoct="{IDS}/binning/concoct/{IDS}_concoct_bins",
        maxbin="{IDS}/binning/maxbin/{IDS}_maxbin_only_bins",
        metabat="{IDS}/binning/metabat/{IDS}_metabat_bins"
    output:
        complete=directory("{IDS}/binning/metawrap/{IDS}_metawrap_bins"),
        bins=directory("{IDS}/binning/metawrap/{IDS}_metawrap_bins/metawrap_{comp}_{cont}_bins".format(IDS = "{IDS}", 
                        comp = config["metawrap"]["completeness"], cont = config["metawrap"]["contamination"]))
    params:
        threads = config["metawrap"]["threads"],
        completeness = config["metawrap"]["completeness"],
        contamination = config["metawrap"]["contamination"]
    resources:
        runtime = config["metawrap"]["time"]
    log:
        out = "{IDS}/logs/binning/metawrap/{IDS}_metawrap.out",
        err = "{IDS}/logs/binning/metawrap/{IDS}_metawrap.err"
    benchmark:
        "{IDS}/benchmarks/binning/metawrap/{IDS}_metawrap.txt"
    shell:
        '''
        pixi run -e metawrap metawrap bin_refinement -t {params.threads} -o {output.complete} -A {input.concoct} \
        -B {input.maxbin} -C {input.metabat} -c {params.completeness} -x {params.contamination} \
        1> {log.out} 2> {log.err}
        '''

rule gtdbtk:
    input:
        "{IDS}/binning/metawrap/{IDS}_metawrap_bins/metawrap_{comp}_{cont}_bins".format(IDS = "{IDS}", 
                        comp = config["metawrap"]["completeness"], cont = config["metawrap"]["contamination"])
    output:
        "{IDS}/taxonomy/{IDS}_gtdbtk/gtdbtk.bac120.summary.tsv"
    params:
        threads = config["gtdbtk"]["threads"],
        gtdbtk_db = config["gtdbtk"]["db"],
        mash_db = "mash_db/",
        basename = "{IDS}/taxonomy/{IDS}_gtdbtk"
    resources:
        runtime = config["gtdbtk"]["time"]
    log:
        out = "{IDS}/logs/taxonomy/{IDS}_gtdbtk.out",
        err = "{IDS}/logs/taxonomy/{IDS}_gtdbtk.err"
    benchmark:
        "{IDS}/benchmarks/taxonomy/{IDS}_gtdbtk.txt"
    shell:
        '''
        export GTDBTK_DATA_PATH={params.gtdbtk_db};
        pixi run -e gtdbtk gtdbtk classify_wf --genome_dir {input} --skani_sketch_dir {params.mash_db} --extension fa \
        --out_dir {params.basename} --cpus {params.threads} 1> {log.out} 2> {log.err}
        '''

rule quantification:
    input:
        pair1="{IDS}/host_filter/{IDS}_unmapped_1.fastq",
        pair2="{IDS}/host_filter/{IDS}_unmapped_2.fastq",
        refined="{IDS}/binning/metawrap/{IDS}_metawrap_bins/metawrap_{comp}_{cont}_bins".format(IDS = "{IDS}", 
                        comp = config["metawrap"]["completeness"], cont = config["metawrap"]["contamination"])
    output:
        "{IDS}/quantification/{IDS}_metawrap_quantification/bin_abundance_table.tab"
    params:
        threads = config["metawrap"]["threads"],
        basename = "{IDS}/quantification/{IDS}_metawrap_quantification"
    resources:
        runtime = config["metawrap"]["time"]
    log:
        out = "{IDS}/logs/quantification/{IDS}_quantification.out",
        err = "{IDS}/logs/quantification/{IDS}_quantification.err"
    benchmark:
        "{IDS}/benchmarks/quantification/{IDS}_quantification.txt"
    shell:
        '''
        pixi run -e metawrap metawrap quant_bins -t {params.threads} -b {input.refined} -o {params.basename} \
        {input.pair1} {input.pair2} 1> {log.out} 2> {log.err}
        '''

rule add_abundance:
    localrule: True
    input:
        abundance="{IDS}/quantification/{IDS}_metawrap_quantification/bin_abundance_table.tab",
        taxonomy="{IDS}/taxonomy/{IDS}_gtdbtk/gtdbtk.bac120.summary.tsv"
    output:
        "{IDS}/final_bins/{IDS}_abundance_taxonomy.tsv"
    log:
        err = "{IDS}/logs/final_bins/{IDS}_add_abundance.err"
    benchmark:
        "{IDS}/benchmarks/final_bins/{IDS}_add_abundance.txt"
    shell:
        '''
        awk 'NR>1 && NR==FNR {{bins[$1]=$2; next}} NR>1 && FNR==1 {{print $0 "\\tAbundance"}} FNR>1 {{if ($1 in bins) \
        print $0 "\\t" bins[$1]}}' {input.abundance} {input.taxonomy} > {output} 2> {log.err}
        '''

rule add_bin_rank:
    localrule: True
    input:
        "{IDS}/final_bins/{IDS}_abundance_taxonomy.tsv"
    output:
        rank="{IDS}/final_bins/{IDS}_last_rank.txt",
        bin="{IDS}/final_bins/{IDS}_rank_bin.txt",
        header="{IDS}/final_bins/{IDS}_rank_bin_header.txt",
        table="{IDS}/final_bins/{IDS}_tax_abun_lrank.tsv"
    log:
        err = "{IDS}/logs/final_bins/{IDS}_add_bin_rank.err"
    benchmark:
        "{IDS}/benchmarks/final_bins/{IDS}_add_bin_rank.txt"
    shell:
        '''
        sed -E 's/;([pcofg]__;){{0,5}}s__\\b//g' {input} | cut -f2 | grep -oP '\\w__[A-Za-z0-9\\-\\s_]+$' | \
        sed 's/[- ]/_/g' > {output.rank} 2> {log.err};
        paste -d '_' {output.rank} <(cut -f1 {input} | tail -n +2) | sed 's/\\./_/g' > {output.bin} 2>> {log.err};
        sed '1s/^/last_rank\\n/' {output.bin} > {output.header} 2>> {log.err};
        paste {input} {output.header} > {output.table} 2>> {log.err}
        '''

rule final_bins:
    localrule: True
    input:
        "{IDS}/final_bins/{IDS}_tax_abun_lrank.tsv"
    output:
        top="{IDS}/final_bins/{IDS}_final_bins.tsv",
        rename="{IDS}/final_bins/{IDS}_rename.tsv"
    log:
        err = "{IDS}/logs/final_bins/{IDS}_final_bins.err"
    benchmark:
        "{IDS}/benchmarks/final_bins/{IDS}_final_bins.txt"
    shell:
        '''
        cut -f1,21,22 {input} | sort -k2nr | grep -v '^user_genome' > {output.top} 2> {log.err};
        cut -f1,3 {output.top} | awk '{{print $1".fa" "\\t" $2".fa"}}' - > {output.rename} 2>> {log.err}
        '''

checkpoint rename_bins:
    localrule: True
    input:
        rename="{IDS}/final_bins/{IDS}_rename.tsv",
        refined="{IDS}/binning/metawrap/{IDS}_metawrap_bins/metawrap_{comp}_{cont}_bins".format(IDS = "{IDS}", 
                        comp = config["metawrap"]["completeness"], cont = config["metawrap"]["contamination"])
    output:
        dir=directory("{IDS}/final_bins/{IDS}_taxa_bins/")
    params:
        path="{IDS}/binning/metawrap/{IDS}_metawrap_bins/metawrap_{comp}_{cont}_bins".format(IDS = "{IDS}", 
                        comp = config["metawrap"]["completeness"], cont = config["metawrap"]["contamination"])
    log:
        err = "{IDS}/logs/final_bins/{IDS}_rename_bins.err"
    benchmark:
        "{IDS}/benchmarks/final_bins/{IDS}_rename_bins.txt"
    shell:
        '''
        path2bins="{params.path}";
        path2out="{output.dir}";
        mkdir {output.dir} 2> {log.err};
        while read old_name new_name; do
            cp "${{path2bins}}/${{old_name}}" "${{path2out}}/${{new_name}}" 2>> {log.err};
        done < {input.rename}
        '''

rule bakta:
    input:
        "{IDS}/final_bins/{IDS}_taxa_bins/{bac}.fa"
    output:
        dir=directory("{IDS}/annotation/bakta/{bac}"),
        tsv="{IDS}/annotation/bakta/{bac}/{bac}.faa"
    params:
        threads = config["bakta"]["threads"],
        bakta_db = config["bakta"]["bakta_db"]
    resources:
        runtime = config["bakta"]["time"]
    log:
        out = "{IDS}/logs/annotation/bakta/{bac}.out",
        err = "{IDS}/logs/annotation/bakta/{bac}.err"
    benchmark:
        "{IDS}/benchmarks/annotation/bakta/{bac}.txt"
    shell:
        '''
        pixi run -e bakta bakta --db {params.bakta_db} --output {output.dir} --force \
        --threads {params.threads} {input} 1> {log.out} 2> {log.err}
        '''

rule deepec:
    input:
        "{IDS}/annotation/bakta/{bac}/{bac}.faa"
    output:
        "{IDS}/annotation/deepec/{bac}/DeepECv2_result.txt"
    params:
        out_dir = "{IDS}/annotation/deepec/{bac}",
        threads = config["deepec"]["threads"],
        script = config["deepec"]["script"],
        g = config["deepec"]["g"]
    resources:
        runtime = config["deepec"]["time"]
    log:
        out = "{IDS}/logs/annotation/deepec/{bac}.out",
        err = "{IDS}/logs/annotation/deepec/{bac}.err"
    benchmark:
        "{IDS}/benchmarks/annotation/deepec/{bac}.txt"
    shell:
        '''
        pixi run -e deepec python {params.script} -i {input} -o {params.out_dir} -g {params.g} -b 128 \
		-cpu {params.threads} 1> {log.out} 2> {log.err}
        '''

def list_bacteria_ann(wildcards):
    bacteria = checkpoints.rename_bins.get(IDS=wildcards.IDS).output[0]
    bac_files = glob_wildcards(os.path.join(bacteria, "{bac}.fa")).bac
    return expand("{IDS}/annotation/deepec/{bac}/DeepECv2_result.txt", IDS = wildcards.IDS, bac = bac_files)

rule aggregate_annotations:
    localrule: True
    input:
        list_bacteria_ann
    output:
        "{IDS}/aggregate_annotations.txt"
    shell:
        '''
        ls {input} > {output} 
        '''

rule gapseq_pathway:
    input:
        "{IDS}/final_bins/{IDS}_taxa_bins/{bac}.fa"
    output:
        pthwy="{IDS}/gapseq/{bac}/{bac}-all-Pathways.tbl",
        rxns="{IDS}/gapseq/{bac}/{bac}-all-Reactions.tbl"
    params:
        basename = "{IDS}/gapseq/{bac}",
        threads = config["gapseq_pthwy"]["threads"]
    resources:
        runtime = config["gapseq_pthwy"]["time"]
    log:
        out = "{IDS}/logs/gapseq/{bac}/gapseq_pathway.out",
        err = "{IDS}/logs/gapseq/{bac}/gapseq_pathway.err"
    benchmark:
        "{IDS}/benchmarks/gapseq/{bac}/gapseq_pathway.txt"
    shell:
        '''
        gapseq find -O -K {params.threads} -p all -t auto -f {params.basename} {input} 1> {log.out} 2> {log.err}
        '''

rule gapseq_transport:
    input:
        "{IDS}/final_bins/{IDS}_taxa_bins/{bac}.fa"
    output:
        "{IDS}/gapseq/{bac}/{bac}-Transporter.tbl"
    params:
        basename = "{IDS}/gapseq/{bac}",
        threads = config["gapseq_trnsprt"]["threads"]
    resources:
        runtime = config["gapseq_trnsprt"]["time"]
    log:
        out = "{IDS}/logs/gapseq/{bac}/gapseq_transport.out",
        err = "{IDS}/logs/gapseq/{bac}/gapseq_transport.err"
    benchmark:
        "{IDS}/benchmarks/gapseq/{bac}/gapseq_transport.txt"
    shell:
        '''
        gapseq find-transport -f {params.basename} -K {params.threads} {input} 1> {log.out} 2> {log.err}
        '''

rule gapseq_draft:
    localrule: True
    input:
        rxns="{IDS}/gapseq/{bac}/{bac}-all-Reactions.tbl",
        pthwy="{IDS}/gapseq/{bac}/{bac}-all-Pathways.tbl",
        transporter="{IDS}/gapseq/{bac}/{bac}-Transporter.tbl"
    output:
        draft="{IDS}/gapseq/{bac}/{bac}-draft.RDS"
    params:
        basename = "{IDS}/gapseq/{bac}"
    log:
        out = "{IDS}/logs/gapseq/{bac}/gapseq_draft.out",
        err = "{IDS}/logs/gapseq/{bac}/gapseq_draft.err"
    benchmark:
        "{IDS}/benchmarks/gapseq/{bac}/gapseq_draft.txt"
    shell:
        '''
        gapseq draft -r {input.rxns} -t {input.transporter} -p {input.pthwy} -f {params.basename} 1> {log.out} \
        2>> {log.err}
        '''

rule gapseq_medium:
    localrule: True
    input:
        draft="{IDS}/gapseq/{bac}/{bac}-draft.RDS",
        pthwy="{IDS}/gapseq/{bac}/{bac}-all-Pathways.tbl"
    output:
        "{IDS}/gapseq/{bac}/{bac}-medium.csv"
    params:
        basename = "{IDS}/gapseq/{bac}"
    log:
        out = "{IDS}/logs/gapseq/{bac}/gapseq_medium.out",
        err = "{IDS}/logs/gapseq/{bac}/gapseq_medium.err"
    benchmark:
        "{IDS}/benchmarks/gapseq/{bac}/gapseq_medium.txt"
    shell:
        '''
        gapseq medium -m {input.draft} -p {input.pthwy} -f {params.basename} 1> {log.out} 2> {log.err}
        '''

rule gapseq_gapfill:
    localrule: True
    input:
        draft="{IDS}/gapseq/{bac}/{bac}-draft.RDS",
        medium="{IDS}/gapseq/{bac}/{bac}-medium.csv"
    output:
        "{IDS}/gapseq/{bac}/{bac}.xml"
    params:
        basename = "{IDS}/gapseq/{bac}"
    log:
        out = "{IDS}/logs/gapseq/{bac}/gapseq_gapfill.out",
        err = "{IDS}/logs/gapseq/{bac}/gapseq_gapfill.err"
    benchmark:
        "{IDS}/benchmarks/gapseq/{bac}/gapseq_gapfill.txt"
    shell:
        '''
        gapseq fill -m {input.draft} -n {input.medium} -f {params.basename} 1> {log.out} 2> {log.err}
        '''

def list_bacteria(wildcards):
    bacteria = checkpoints.rename_bins.get(IDS=wildcards.IDS).output[0]
    bac_files = glob_wildcards(os.path.join(bacteria, "{bac}.fa")).bac
    return expand("{IDS}/gapseq/{bac}/{bac}.xml", IDS = wildcards.IDS, bac = bac_files)

rule aggregate_models:
    localrule: True
    input:
        list_bacteria
    output:
        "{IDS}/aggregate.txt"
    shell:
        '''
        ls {input} > {output} 
        '''
