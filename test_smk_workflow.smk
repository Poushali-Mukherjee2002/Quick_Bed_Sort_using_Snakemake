CHROMS = [
    line.strip()
    for line in open("selection.tsv", encoding="utf-8")
    if line.strip()
]

INPUT_FILES = config.get("files", ["shuf.a.bed.gz", "shuf.b.bed.gz"])
if isinstance(INPUT_FILES, str):
    INPUT_FILES = [f.strip() for f in INPUT_FILES.split(",") if f.strip()]

FINAL_OUTPUT = config.get("output", "results/custom_sorted.bed")

rule all:
    input:
        FINAL_OUTPUT

rule split:
    input:
        beds=INPUT_FILES,
        selection="selection.tsv"
    output:
        temp(expand("tmp/split/{chrom}.bed", chrom=CHROMS))
    shell:
        """
        zcat {input.beds} | python3 split_bed_file.py {input.selection} tmp/split
        """

rule sort:
    input:
        "tmp/split/{chrom}.bed"
    output:
        temp("tmp/sorted/{chrom}.sorted.bed")
    shell:
        """
        sort -k2,2n -k3,3n {input} > {output}
        """

rule merge:
    input:
        expand("tmp/sorted/{chrom}.sorted.bed", chrom=CHROMS)
    output:
        FINAL_OUTPUT
    shell:
        """
        mkdir -p results
        cat {input} > {output}
        """
