#!/bin/sh

#$ -S /bin/sh
#$ -cwd
#$ -l s_vmem=16G -l mem_req=16G

array=("BTK1" "BTK2" "BTK3" "BTK4" "BTK5")

for name in "${array[@]}";
do
/home/yuki-m-higashi/soft/hisat2/hisat2-2.1.0/hisat2 \
    -p 4 \
    -x /home/yuki-m-higashi/reference/ensemble_galgal6/galgal6_hisat2_yuki/galgal6_hisat2_yuki \
    --dta-cufflinks \
    -1 ../../../../../raw_data/forRNA_BTvsNBT_OkaRIR_HFP/clean/"$name"/"$name"_1.fq.gz \
    -2 ../../../../../raw_data/forRNA_BTvsNBT_OkaRIR_HFP/clean/"$name"/"$name"_2.fq.gz \
    -S "$name".sam

/home/yuki-m-higashi/soft/samtools-1.9/samtools sort \
	-O bam \
	-o "$name".bam \
	"$name".sam;

rm "$name".sam;

done