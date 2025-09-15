#!/bin/bash
#SBATCH --account=OD-230314
#SBATCH --job-name=truffles3
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --mem=96G
#SBATCH --time=7-0
#SBATCH --array=1

##*************************************************************************##
##                     BLAST  NCBInt                                       ##          
##*************************************************************************##
module load python
python3 HitRefiner.py \
  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_blast_output_ncbi.txt \
  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/ \
  -c Tmel_1_1_blast_filtered_output_ncbint_95 \
  -d 0.95 -e 50 -f 0.7 -g 95
