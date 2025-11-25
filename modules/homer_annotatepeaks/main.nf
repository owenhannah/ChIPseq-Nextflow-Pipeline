#!/usr/bin/env nextflow

process ANNOTATE {

    label 'process_single'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    path(genome)
    path(filtered_bed)
    path(gtf)
    

    output:
    path("annotated_peaks.txt")


    shell:
    """
    annotatePeaks.pl ${filtered_bed} ${genome} -gtf ${gtf} > annotated_peaks.txt
    """

    stub:
    """
    touch annotated_peaks.txt
    """
}



