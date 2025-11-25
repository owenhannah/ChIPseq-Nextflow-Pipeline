#!/usr/bin/env nextflow

process FIND_MOTIFS_GENOME {

    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    path(bed)
    path(genome)

    output:
    path("motifs")

    shell:
    """
    findMotifsGenome.pl ${bed} ${genome} motifs
    """

    stub:
    """
    mkdir motifs
    """
}


