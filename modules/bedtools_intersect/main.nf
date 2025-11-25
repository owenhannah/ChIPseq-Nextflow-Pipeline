#!/usr/bin/env nextflow

process BEDTOOLS_INTERSECT {

    label 'process_medium'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir params.outdir, mode:'copy'
    
    input:
    tuple path(bed_a), path(bed_b)
    
    output:
    path("intersect_peaks.bed")
    
    shell:
    """
    bedtools intersect -a ${bed_a} -b ${bed_b} > intersect_peaks.bed
    """

    stub:
    """
    touch repr_peaks.bed
    """
}