#!/bin/bash
#SBATCH --job-name=samtools_cov
#SBATCH --cpus-per-task=1
#SBATCH --mem=4G
#SBATCH --time=02:00:00
#SBATCH --output=samtools_cov_poolRIR_%j.out
#SBATCH --error=samtools_cov_poolRIR_%j.err

# samtools が module 管理なら必要
# module load samtools

# 作業ディレクトリへ移動
cd /lustre10/home/yuki-m-higashi/Featherpecking/popoolation2/RIR_HFPvsLFP/map

# coverage を計算してファイルに保存
samtools coverage Sample_RIR_okazakiHFPpool_L1_L2.sort.bam > Sample_RIR_okazakiHFPpool_L1_L2.sort.bam_coverage.txt

samtools coverage Sample_RIR_okazakiLFPpool_L1_L2.sort.bam > Sample_RIR_okazakiLFPpool_L1_L2.sort.bam_coverage.txt

samtools coverage Sample_RIRAkiPurepool.sort.bam > Sample_RIRAkiPurepool.sort.bam_coverage.txt