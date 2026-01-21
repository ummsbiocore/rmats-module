#!/usr/bin/env python3

import argparse, csv, os, shutil
from collections import defaultdict

def main(args):

	comparisons = read_comparisons(args.comparisons)
	groups = read_groups(args.groups)

	for comparison in comparisons:

		control_samples = groups[comparison[0]]
		treatment_samples = groups[comparison[1]]
		name = comparison[2]
		directory_name = '%s_out' % (name)

		os.mkdir(directory_name)

		with open('%s/controls.txt' % (directory_name), 'w') as out:
			out.write(','.join(['%s.bam' % (control) for control in control_samples]))

		with open('%s/treatments.txt' % (directory_name), 'w') as out:
			out.write(','.join(['%s.bam' % (treatment) for treatment in treatment_samples]))

		for control in control_samples:
			shutil.copy('%s.rmats' % (control), '%s/%s.rmats' % (directory_name, control))

		for treatment in treatment_samples:
			shutil.copy('%s.rmats' % (treatment), '%s/%s.rmats' % (directory_name, treatment))

def read_comparisons(comparison_infile):

	comparisons = []

	with open(comparison_infile) as infile:
		dialect = csv.Sniffer().sniff(infile.readline(), delimiters=',\t')
		infile.seek(0)
		reader = csv.reader(infile, dialect)
		header = next(reader)
		
		header = [i.replace('\ufeff', '').lower() for i in header]

		control_column = header.index('controls')
		treats_column = header.index('treats')
		names_column = header.index('names')

		for line in reader:

			comparisons.append((line[treats_column], line[control_column], line[names_column]))

		return comparisons

def read_groups(group_infile):

	groups = defaultdict(list)

	with open(group_infile) as infile:
		dialect = csv.Sniffer().sniff(infile.readline(), delimiters=',\t')
		infile.seek(0)
		reader = csv.reader(infile, dialect)
		header = next(reader)

		header = [i.replace('\ufeff', '').lower() for i in header]

		sample_name_column = header.index('sample_name')
		group_name_column = header.index('group')

		for line in reader:
			groups[line[group_name_column]].append(line[sample_name_column])

	return groups

def parseArguments():
	parser = argparse.ArgumentParser(prog="prepare_comparisons", description='', usage='%(prog)s [options]')
	
	input_args = parser.add_argument_group('Input')
	input_args.add_argument('-g', '--groups', required=True, help='Name of groups file.', metavar='', dest='groups')
	input_args.add_argument('-x', '--comparisons', required=True, help='Name of comparisons file.', metavar='', dest='comparisons')

	return parser.parse_args()

if __name__ == "__main__":
	args = parseArguments()
	main(args)