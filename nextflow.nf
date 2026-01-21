$HOSTNAME = ""
params.outdir = 'results'  


if (!params.input){params.input = ""} 
if (!params.gtf){params.gtf = ""} 
if (!params.groups_file){params.groups_file = ""} 
if (!params.compare_file){params.compare_file = ""} 
if (!params.library_type){params.library_type = ""} 
if (!params.read_length){params.read_length = ""} 

if (params.input){
   Channel.fromPath(params.input, type: 'any').map{ file -> tuple(file.baseName, file) }.set{g_1_0_g_2}
} else {
	g_1_0_g_2 = Channel.empty()
}
g_1_0_g_9 = file(params.input, type: 'any')
g_3_3_g_2 = file(params.gtf, type: 'any')
g_3_3_g_9 = file(params.gtf, type: 'any')
g_6_1_g_5 = file(params.groups_file, type: 'any')
g_7_2_g_5 = file(params.compare_file, type: 'any')
Channel.value(params.library_type).set{g_10_1_g_2}
(g_10_1_g_9) = [g_10_1_g_2]
Channel.value(params.read_length).set{g_11_2_g_2}
(g_11_2_g_9) = [g_11_2_g_2]

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 10 
}
//* platform
//* platform
//* autofill

process rMATS_prep {

input:
 tuple val(name), file(bam)
 val library_type
 val read_length
 path gtf

output:
 path "${name}.rmats"  ,emit:g_2_rmats00_g_5 

container 'quay.io/viascientific/rmats:1.0.0'


script:

"""

mkdir ${name}
echo ${bam} > sample_list.txt
/rmats/rmats.py --b1 sample_list.txt --gtf ${gtf} -t ${library_type} --readLength ${read_length} --nthread $task.cpus --od output --tmp temp --task prep

basename=\$(basename temp/*.rmats | cut -d. -f1)

cp temp/\${basename}.rmats ${name}.rmats
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 10 
}
//* platform
//* platform
//* autofill

process prepare_comparisons {

input:
 path rmats
 path groups
 path comparisons

output:
 path "*"  ,emit:g_5_directory04_g_9 

container 'python'

script:

"""
prepare_comparisons.py --groups ${groups} --comparisons ${comparisons}
"""
}

//* autofill
if ($HOSTNAME == "default"){
    $CPU  = 4
    $MEMORY = 10 
}
//* platform
//* platform
//* autofill

process rmats_post {

publishDir params.outdir, mode: 'copy', saveAs: {filename -> if (filename =~ /.*$/) "rMATS/$filename"}
input:
 path bams
 val library_type
 val read_length
 path gtf
 path input

output:
 path "*"  ,emit:g_9_directory00 

container 'quay.io/viascientific/rmats:1.0.0'

script:

String name = input.toString() - "_out"

"""
mv ${input}/* .
/rmats/rmats.py --b1 treatments.txt --b2 controls.txt --gtf ${gtf} -t ${library_type} --readLength ${read_length} --nthread $task.cpus --od ${name} --tmp . --task post
rm -r ${name}/tmp
rm *.bam
rm *.rmats
rm controls.txt
rm treatments.txt
rm *.gtf
cd ${name}
for filename in *; do mv "\$filename" "${name}_\$filename"; done
"""
}


workflow {


rMATS_prep(g_1_0_g_2,g_10_1_g_2,g_11_2_g_2,g_3_3_g_2)
g_2_rmats00_g_5 = rMATS_prep.out.g_2_rmats00_g_5


prepare_comparisons(g_2_rmats00_g_5.collect(),g_6_1_g_5,g_7_2_g_5)
g_5_directory04_g_9 = prepare_comparisons.out.g_5_directory04_g_9


rmats_post(g_1_0_g_9.collect(),g_10_1_g_9,g_11_2_g_9,g_3_3_g_9,g_5_directory04_g_9.flatten())
g_9_directory00 = rmats_post.out.g_9_directory00


}

workflow.onComplete {
println "##Pipeline execution summary##"
println "---------------------------"
println "##Completed at: $workflow.complete"
println "##Duration: ${workflow.duration}"
println "##Success: ${workflow.success ? 'OK' : 'failed' }"
println "##Exit status: ${workflow.exitStatus}"
}
