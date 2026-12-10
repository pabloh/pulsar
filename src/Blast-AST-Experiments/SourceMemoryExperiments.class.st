Class {
	#name : 'SourceMemoryExperiments',
	#superclass : 'MemoryExperiments',
	#classInstVars : [
		'methodsSource'
	],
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

{ #category : 'saving' }
SourceMemoryExperiments class >> methodsSource [
	^methodsSource
]

{ #category : 'souce code space' }
SourceMemoryExperiments class >> removeMethodsSourceAtTheImage [
	methodsSource := OrderedCollection new.
]

{ #category : 'saving' }
SourceMemoryExperiments class >> saveMethodsSourceAtTheImage [
	methodsSource := OrderedCollection new: self allDefinedMethodsCount .
	
	self allDefinedMethodsDo: [ :aMethod | methodsSource add: aMethod sourceCode ]
]

{ #category : 'saving' }
SourceMemoryExperiments class >> saveNothing [
	methodsSource := nil.

]
