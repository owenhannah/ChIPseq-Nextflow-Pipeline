#!/usr/bin/env nextflow

process BEDTOOLS_REMOVE {

    label 'process_medium'
    container 'ghcr.io/bf528/bedtools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    path(blacklist)
    path(bed)

    output:
    path("${bed.baseName}_peaks_filtered.bed")

    shell:
    """
    bedtools intersect -v -a ${bed} -b ${blacklist} > !{bed.baseName}_peaks_filtered.bed
    """

    stub:
    """
    touch repr_peaks_filtered.bed
    """
}