#!/bin/bash
#SBATCH --account=OD-230314
#SBATCH --job-name=truffles2
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --mem=96G
#SBATCH --time=7-0
#SBATCH --array=1

##*************************************************************************##
##                     BLAST  NCBInt                                       ##          
##*************************************************************************##
module load blast+
blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1.centroids.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_blast_output_ncbi2.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/databases/NCBI_nt_DB/nt \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"