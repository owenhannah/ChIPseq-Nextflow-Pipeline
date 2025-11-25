#!/usr/bin/env nextflow

process MULTIBWSUMMARY {

    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    path(bw)

    output:
    path("bw_all.npz")


    shell:
    """
    multiBigwigSummary bins -b ${bw.join(' ')} -o bw_all.npz
    """

    stub:
    """
    touch bw_all.npz
    """
}