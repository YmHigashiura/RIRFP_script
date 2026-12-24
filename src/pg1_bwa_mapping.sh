#!/bin/sh

#$ Shebang

bwa mem -M -t 16 /lustre10/home/yuki-m-higashi/reference/ensemble_galgal6/galgal6.fa  ../../../raw_data/poolsample_Okazaki_Akita_2018/akita/RIRAkiPurepool_1.fq.gz ../../../raw_data/poolsample_Okazaki_Akita_2018/akita/RIRAkiPurepool_2.fq.gz | apptainer exec /usr/local/biotools/s/samtools:1.3.1--5 samtools view -bS -  >map/Sample_RIRAkiPurepool.bam