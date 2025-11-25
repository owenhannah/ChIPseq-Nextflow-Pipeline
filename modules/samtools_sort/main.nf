#!/usr/bin/env nextflow

process SAMTOOLS_SORT {

    label 'process_low'
    container 'ghcr.io/bf528/samtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(name), path(bam)

    output:
    tuple val(name), path("${bam.baseName}.sorted.bam")

    shell:
    """ 
    samtools sort -@ $task.cpus $bam > ${bam.baseName}.sorted.bam
    samtools index ${bam.baseName}.sorted.bam
    """

    stub:
    """
    touch ${sample_id}.stub.sorted.bam
    """
}