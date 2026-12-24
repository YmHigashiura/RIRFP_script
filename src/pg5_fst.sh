#!/bin/sh

#$ Shebang

perl /lustre10/home/yuki-m-higashi/local/popoolation2_1201/fst-sliding.pl --input Sample_RIR_okazakiHFPvsAkiPureLFP_pool.java.sync --output Sample_RIR_OkavsAki_w10kbs2kbp50_relaxed.fst --min-count 2 --min-coverage 50 --max-coverage 200 --min-covered-fraction 0.3 --window-size 10000 --step-size 2000 --pool-size 50