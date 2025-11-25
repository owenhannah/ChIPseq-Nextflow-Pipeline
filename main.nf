// Include your modules here
include {FASTQC} from './modules/fastqc'
include {TRIM} from './modules/trimmomatic'
include {BOWTIE2_BUILD} from './modules/bowtie2_build'
include {BOWTIE2_ALIGN} from './modules/bowtie2_align'
include {SAMTOOLS_SORT} from './modules/samtools_sort'
include {SAMTOOLS_IDX} from './modules/samtools_idx'
include {SAMTOOLS_FLAGSTAT} from './modules/samtools_flagstat'
include {BAMCOVERAGE} from './modules/deeptools_bamcoverage'
include {MULTIQC} from './modules/multiqc'
include {MULTIBWSUMMARY} from './modules/deeptools_multibwsummary'
include {PLOTCORRELATION} from './modules/deeptools_plotcorrelation'
include {TAGDIR} from './modules/homer_maketagdir'
include {FINDPEAKS} from './modules/homer_findpeaks'
include {POS2BED} from './modules/homer_pos2bed'
include {BEDTOOLS_INTERSECT} from './modules/bedtools_intersect'
include {BEDTOOLS_REMOVE} from './modules/bedtools_remove'
include {ANNOTATE} from './modules/homer_annotatepeaks'
include {COMPUTEMATRIX} from './modules/deeptools_computematrix'
include {PLOTPROFILE} from './modules/deeptools_plotprofile'
include {FIND_MOTIFS_GENOME} from './modules/homer_findmotifsgenome'

workflow {
    
    //read_ch 
    Channel.fromPath(params.samplesheet)
    | splitCsv( header: true )
    | map{ row -> tuple(row.name, file(row.path)) }
    | set { read_ch }
    /*
    [INPUT_rep1_subset, /projectnb/bf528/materials/project-3-chipseq/subsampled_files/INPUT_rep1.subset.fastq.gz]
    [INPUT_rep2_subset, /projectnb/bf528/materials/project-3-chipseq/subsampled_files/INPUT_rep2.subset.fastq.gz]
    [IP_rep1_subset, /projectnb/bf528/materials/project-3-chipseq/subsampled_files/IP_rep1.subset.fastq.gz]
    [IP_rep2_subset, /projectnb/bf528/materials/project-3-chipseq/subsampled_files/IP_rep2.subset.fastq.gz]
    */

    FASTQC(read_ch)
    TRIM(read_ch, params.adapter_fa)

    BOWTIE2_BUILD(params.genome)
    BOWTIE2_ALIGN(TRIM.out.fastq, BOWTIE2_BUILD.out)

    SAMTOOLS_SORT(BOWTIE2_ALIGN.out)
    SAMTOOLS_IDX(SAMTOOLS_SORT.out)
    SAMTOOLS_FLAGSTAT(BOWTIE2_ALIGN.out)

    BAMCOVERAGE(SAMTOOLS_IDX.out)

    multiqc_ch = FASTQC.out.zip
                    .map{sample_id, file -> file}
                    .mix( TRIM.out.log.map { sample_id, file -> file } )
                    .mix(SAMTOOLS_FLAGSTAT.out.map { sample_id, file -> file })
                    .collect()

    MULTIQC(multiqc_ch)

    //bigwig_list_ch = BAMCOVERAGE.out.collect()
    bigwig_list_ch = BAMCOVERAGE.out.map { sample_id, bw -> bw }.collect()

    MULTIBWSUMMARY(bigwig_list_ch)
    PLOTCORRELATION(MULTIBWSUMMARY.out, params.corrtype)

    
    TAGDIR(BOWTIE2_ALIGN.out)
    
    pairs_ch = TAGDIR.out
    .map { sample_name, tags ->
        def rep = (sample_name =~ /rep(\d+)/)[0][1]
        def type = sample_name.startsWith('IP_') ? 'ip' : 'input'
        tuple("rep${rep}", type, tags)
    }
    .groupTuple(by: 0)
    .map { rep, types, tags ->
        def ip_idx = types.indexOf('ip')
        def input_idx = types.indexOf('input')
        tuple(rep, tags[ip_idx], tags[input_idx])
    }


    FINDPEAKS(pairs_ch)
    POS2BED(FINDPEAKS.out)


    POS2BED.out
        .map { rep, bed -> bed }  // Extract just the BED files
        .collect()  // Collect all BED files into a list
        .map { beds -> tuple(beds[0], beds[1]) }  // Create tuple of (bed1, bed2)
        .set { intersect_ch }

    BEDTOOLS_INTERSECT(intersect_ch)
    BEDTOOLS_REMOVE(params.blacklist, BEDTOOLS_INTERSECT.out)

    ANNOTATE(params.genome, BEDTOOLS_REMOVE.out, params.gtf)


    ip_bigwigs = BAMCOVERAGE.out
        .filter { sample_id, bw -> !sample_id.toLowerCase().contains('input') }
        .map { sample_id, bw -> tuple(sample_id, bw) }
        .collect()
    ip_bigwigs.view()


    COMPUTEMATRIX(ip_bigwigs, params.hg38, params.window)

    PLOTPROFILE(COMPUTEMATRIX.out)

    FIND_MOTIFS_GENOME(BEDTOOLS_REMOVE.out, params.genome)


}