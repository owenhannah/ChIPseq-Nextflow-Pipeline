#!/usr/bin/env nextflow

process COMPUTEMATRIX {
    
    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    tuple val(sample_id), path(bigwig)
    path(bed)
    val(window)

    output:
    tuple val(sample_id), path("${sample_id}_matrix.gz")

    shell:
    """
    computeMatrix scale-regions -S ${bigwig} -R ${bed} -b ${window} -a ${window} --outFileName ${sample_id}_matrix.gz
    """


    stub:
    """
    touch ${sample_id}_matrix.gz
    """
}