#!/usr/bin/env nextflow

process PLOTCORRELATION {

    label 'process_medium'
    container 'ghcr.io/bf528/deeptools:latest'
    publishDir params.outdir, mode:'copy'

    input:
    path(summary)
    val(corrtype)

    output:
    path("correlation_plot.png")


    shell:
    """
    plotCorrelation -in ${summary} -c ${corrtype} -p heatmap -o correlation_plot.png
    """

    stub:
    """
    touch correlation_plot.png
    """
}






