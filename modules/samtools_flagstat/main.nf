#!/usr/bin/env nextflow

process SAMTOOLS_FLAGSTAT {

    label 'process_medium'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(sample_id), path(bai)

    output:
    tuple val(sample_id), path("${sample_id}_flagstat.txt")

    shell:
    """
    samtools flagstat ${bai} > ${sample_id}_flagstat.txt
    """


    stub:
    """
    touch ${sample_id}_flagstat.txt
    """
}