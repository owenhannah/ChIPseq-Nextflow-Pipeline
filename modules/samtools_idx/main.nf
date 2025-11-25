#!/usr/bin/env nextflow

process SAMTOOLS_IDX {

    label 'process_medium'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(name), path(bam)

    output:
    tuple val(name), path(bam), path("${name}.sorted.bam.bai")

    shell:
    """
    samtools index ${bam.baseName}.bam
    """

    stub:
    """
    touch ${sample_id}.stub.sorted.bam.bai
    """
}