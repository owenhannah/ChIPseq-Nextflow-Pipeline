#!/usr/bin/env nextflow

process FINDPEAKS {

    label 'process_medium'
    container 'ghcr.io/bf528/homer_samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(rep), path(ip_tags), path(input_tags)

    output:
    tuple val(rep), path("${rep}_peaks.txt")

    shell:
    """
    findPeaks ${ip_tags} \
        -style factor \
        -i ${input_tags} \
        > ${rep}_peaks.txt
    """
  

    stub:
    """
    touch ${rep}_peaks.txt
    """
}


