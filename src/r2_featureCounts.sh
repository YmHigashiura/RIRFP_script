#!/bin/bash

# Gene-level read counting
# Software: featureCounts v2.0.6
# Reference genome: galgal6

featureCounts \
    -T 8 \
    -p \
    --countReadPairs \
    -t exon \
    -g gene_id \
    -s 2 \
    -a /home/yuki-m-higashi/reference/ensemble_galgal6/galgal6.gtf \
    -o ../featurecounts/galgal6_gene_counts.txt \
    BTK1.bam \
    BTK2.bam \
    BTK3.bam \
    BTK4.bam \
    BTK5.bam \
    ../NBT/NBTK1.bam \
    ../NBT/NBTK2.bam \
    ../NBT/NBTK3.bam \
    ../NBT/NBTK4.bam \
    ../NBT/NBTK5.bam