#!/bin/bash
#SBATCH --account=OD-230314
#SBATCH --job-name=truffles
#SBATCH --nodes=1
#SBATCH --ntasks=16
#SBATCH --mem=96G
#SBATCH --time=7-0
#SBATCH --array=1-2


#convert to fasta

#awk 'NR%4==1{print ">"substr($0,2)} NR%4==2{print $0}' Tmag_1.fastq > Tmag_1.fasta
#awk 'NR%4==1{print ">"substr($0,2)} NR%4==2{print $0}' Tmel_1.fastq  > Tmel_1.fasta 



#Tmag_1.fasta mv /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1.fasta /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/
#Tmel_1.fasta mv /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1.fasta /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/

#t_magnatum_ref.fna mv /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/t_magnatum_ref.fna /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/ref_genomes/
#Tmel_genome.fna mv /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_genome.fna /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/ref_genomes/

#scripts /datasets/work/hb-bacterial-genomes/work/netsanet/scripts/truffles.sh



#THIS THINKG BELOW WORKED


## (recommended) grab an interactive compute node first
#salloc -A OD-230314 -c 32 --mem=120G -t 24:00:00

#module load vsearch
#module load seqkit || true

#cd /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1

## 1) dereplicate (ASV-like; single-threaded)
#vsearch --derep_fulllength Tmag_1.fasta --output Tmag_1.derep.fasta --sizeout

## 2) sort by abundance (single-threaded)
#vsearch --sortbysize Tmag_1.derep.fasta --output Tmag_1.derep.sorted.fasta --minsize 1

## 3) select top 500 sequences for pairwise (%id) step
##    (pick ONE of these two lines)
#seqkit head -n 500 Tmag_1.derep.sorted.fasta > Tmag_1.top500.fasta
## OR if seqkit is not available:
## awk 'BEGIN{RS=">";ORS=""} NR==1{next} {print ">"$0; if(++c==500) exit}' Tmag_1.derep.sorted.fasta > Tmag_1.top500.fasta

## 4) all-vs-all identity (BLAST-style %id in col 3)
#vsearch --allpairs_global Tmag_1.top500.fasta --acceptall --iddef 2 --threads 32 --blast6out Tmag_1_pairs.tsv

## quick peek of highest identities
#awk '{print $1,$2,$3}' Tmag_1_pairs.tsv | sort -k3,3nr | head -50 > Tmag_1_pairs_top50.txt

## 5) cluster to get final centroids + consensus (use these for BLAST)
#vsearch --cluster_fast Tmag_1.derep.fasta \
#  --id 0.997 --strand plus --sizein --sizeout --threads 32 \
#  --centroids Tmag_1.centroids.fasta \
#  --consout   Tmag_1.consensus.fasta \
#  --uc        Tmag_1.clusters.uc
  
  

##*************************************************************************##
##                     BLAST  NCBInt                                       ##          
##*************************************************************************##

module load blast+

blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1.centroids.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1_blast_output_ncbi.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/databases/NCBI_nt_DB/nt \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"


##*************************************************************************##
##                     BLAST  NCBInt                                       ##          
##*************************************************************************##
module load blast+
blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1.centroids.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_blast_output_ncbi2.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/databases/NCBI_nt_DB/nt \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"
	

##*************************************************************************##
##                     BLAST HitRefiner NCBInt                             ##          
##*************************************************************************##

module load python
python3 HitRefiner.py \
  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1_blast_output_ncbi.txt \
  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/ \
  -c Tmag_1_blast_filtered_output_ncbint \
  -d 0.7 -e 50 -f 0.7 -g 90




##*************************************************************************##
##                     BLAST HitRefiner NCBInt                             ##          
##*************************************************************************##

#module load python
#python3 HitRefiner.py \
#  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_blast_output_ncbi.txt \
#  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/ \
#  -c Tmel_1_blast_filtered_output_ncbint \
#  -d 0.7 -e 50 -f 0.7 -g 90




##*************************************************************************##
##                     BLAST  Genome1                                      ##          
##*************************************************************************##

module load blast+

blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1.centroids.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1_vs_TmagnatumGenome.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/ref_genomes/t_magnatum_ref.fna \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"
	
	

module load blast+

blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1_vs_TmagnatumGenome_original_fasta.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/ref_genomes/t_magnatum_ref.fna \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"	


##*************************************************************************##
##                     BLAST  Genome2                                      ##          
##*************************************************************************##

blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1.centroids.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_vs_TmelGenome.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/ref_genomes/Tmel_genome.fna \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"
	
	
module load blast+

blastn -query /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1.fasta \
    -out /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_vs_TmelGenome_original_fasta.txt \
    -db /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/ref_genomes/Tmel_genome.fna \
    -num_threads 16 \
    -outfmt "6 qseqid sacc stitle qseq sseq nident mismatch pident length evalue bitscore qstart qend sstart send gapopen gaps qlen slen"




##*************************************************************************##
##                     BLAST HitRefiner Genome1                            ##          
##*************************************************************************##

module load python
python3 /datasets/work/hb-bacterial-genomes/work/netsanet/scripts/HitRefiner.py \
  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1_vs_TmagnatumGenome.txt \
  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/ \
  -c Tmag_1_blast_filtered_output_TmagRefGenome \
  -d 0.7 -e 50 -f 0.7 -g 90


module load python
python3 /datasets/work/hb-bacterial-genomes/work/netsanet/scripts/HitRefiner.py \
  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/Tmag_1_vs_TmagnatumGenome_original_fasta.txt \
  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmag_1/ \
  -c Tmag_1_blast_filtered_output_TmagRefGenome_originalFasta \
  -d 0.7 -e 50 -f 0.7 -g 90


##*************************************************************************##
##                     BLAST HitRefiner Genome2                            ##          
##*************************************************************************##

module load python
python3 /datasets/work/hb-bacterial-genomes/work/netsanet/scripts/HitRefiner.py \
  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_vs_TmelGenome.txt \
  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/ \
  -c Tmel_1_blast_filtered_output_TmelRefGenome \
  -d 0.7 -e 50 -f 0.7 -g 90

python3 /datasets/work/hb-bacterial-genomes/work/netsanet/scripts/HitRefiner.py \
  -a /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/Tmel_1_vs_TmelGenome_original_fasta.txt \
  -b /datasets/work/hb-bacterial-genomes/work/netsanet/truffles/Tmel_1/ \
  -c Tmel_1_blast_filtered_output_TmelRefGenome_originalFasta \
  -d 0.7 -e 50 -f 0.7 -g 90
# ______________
#< END of CODE! >
#  -------------
#                   __
#                  / _)
#         _.----._/ /
#       /          /
#   __/ (  |  (   |
# /__.-'|_|--|_ |
#

