Class {
	#name : 'SourceMemoryExperiments',
	#superclass : 'MemoryExperiments',
	#category : 'Blast-AST-Experiments-Manifest',
	#package : 'Blast-AST-Experiments',
	#tag : 'Manifest'
}

{ #category : 'souce code space' }
SourceMemoryExperiments class >> allSourceCodeSizeInMemory [
	|result|
	result := 0.	
	self allDefinedMethodsDo: [ :aMethod  |
		result := result + aMethod sourceCode sizeInMemory 
	].
	^ result
]

{ #category : 'souce code space' }
SourceMemoryExperiments class >> allSourceCodeZippedSizeInMemory [
	|result|
	result := 0.	
	self allDefinedMethodsDo: [ :aMethod  |
		result := result + aMethod sourceCode zipped sizeInMemory 
	].
	^ result
]
