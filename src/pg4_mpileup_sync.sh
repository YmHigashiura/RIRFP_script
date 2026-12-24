#!/bin/sh

#$ Shebang

samtools mpileup -B ../map/Sample_RIR_okazakiHFPpool_L1_L2.sort.bam ../map/Sample_RIRAkiPurepool.sort.bam > Sample_RIR_okazakiHFPvsAkiPureLFP_pool.sort.mpileup

java -ea -Xmx7g -jar /lustre10/home/yuki-m-higashi/local/popoolation2_1201/mpileup2sync.jar --input Sample_RIR_okazakiHFPvsAkiPureLFP_pool.sort.mpileup --output Sample_RIR_okazakiHFPvsAkiPureLFP_pool.java.sync --fastq-type sanger --min-qual 20 --threads 8