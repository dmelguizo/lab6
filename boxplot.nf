#!/usr/bin/env nextflow

params.cutoff=10

process filterExp {
 input:
 path expData
 val cutoff
 output:
 path "expression_filtered_1.txt"
 script:
 """
 #!/usr/bin/env Rscript
 data<-read.table("$expData", as.is=TRUE, header=TRUE, sep='\\t', row.names=1)
 data_filt<-data[which(rowMeans(data) >= $cutoff),]
 write.table(data_filt,"expression_filtered_1.txt", sep='\\t')
 """
}
process boxplot {
 input:
 path expData
 output:
 path "boxplot_1.pdf"
 script:
 """
 #!/usr/bin/env Rscript
 data_filt<-read.table("$expData", as.is=TRUE, header=TRUE, sep='\\t', row.names=1)
 pdf("boxplot_1.pdf")
 par(mar = c(10, 4, 2, 2))
 boxplot(data_filt,las=2)
 dev.off()
 """
}
workflow {
 inputFile=Channel.fromPath(params.input)
 filteredData=filterExp(inputFile,params.cutoff)
 boxplot(filteredData)
}
