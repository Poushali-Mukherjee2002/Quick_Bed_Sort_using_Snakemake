# Snakemake BED Chromosome Sorter

An automated [Snakemake](https://snakemake.readthedocs.io/) workflow that splits gzipped BED files by a custom chromosome list, sorts genomic intervals numerically in parallel per chromosome, and merges the results into a single BED file.

## How It Works

1. **Chromosome-aware splitting (`split`):** Reads `selection.tsv` to determine the target chromosomes and their output order, decompresses the input `.bed.gz` files with `zcat`, and streams records into per-chromosome temporary BED files via `split_bed_file.py`.
2. **Parallel interval sorting (`sort`):** Sorts each chromosome's temporary BED file independently in parallel (`sort -k2,2n -k3,3n`) across the requested number of cores.
3. **Ordered merging (`merge`):** Concatenates the per-chromosome sorted files in the exact order specified in `selection.tsv` into `results/custom_sorted.bed` and automatically cleans up `temp()` intermediate files.

## Files Included

```text
.
├── test_smk_workflow.smk   # Snakemake workflow definition
├── split_bed_file.py       # Streams input BED/GZ records into per-chromosome files
├── selection.tsv           # Ordered list of target chromosomes (one per line)
├── toy_a.bed.gz            # Subsampled toy BED input A
├── toy_b.bed.gz            # Subsampled toy BED input B
└── README.md
```

## Requirements

* Linux / WSL with `bash`, `zcat`, `sort`, `cat`, `python3`, and `snakemake`
* A `selection.tsv` file defining target chromosomes and order, plus input `.bed.gz` files (the included `toy_a.bed.gz` and `toy_b.bed.gz` files or your own `.bed.gz` datasets passed via `--config`)

## Usage

### 1. Dry Run
Preview the workflow DAG and planned jobs without executing any steps:

```bash
snakemake -s test_smk_workflow.smk -n --cores 4 --config files='["toy_a.bed.gz", "toy_b.bed.gz"]'
```

### 2. Run the Workflow
Generate `results/custom_sorted.bed` and automatically remove temporary intermediate files:

```bash
snakemake -s test_smk_workflow.smk --cores 4 --config files='["toy_a.bed.gz", "toy_b.bed.gz"]'
```

### Optional: Compress the Output with `gzip`
The pipeline keeps `results/custom_sorted.bed` uncompressed by default for faster execution and direct downstream inspection, but you can compress it afterward if desired:

```bash
gzip -k results/custom_sorted.bed
```

## Verification

Confirm that chromosomes appear in the expected order:

```bash
awk '{print $1}' results/custom_sorted.bed | uniq
```
