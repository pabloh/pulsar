Class {
	#name : 'AstSizeInMemoryVisitorTest',
	#superclass : 'TestCase',
	#category : 'Blast-AST-Experiments-Tests',
	#package : 'Blast-AST-Experiments',
	#tag : 'Tests'
}

{ #category : 'helpers' }
AstSizeInMemoryVisitorTest >> assert: aNode addsWhitespaceSize: expectedBytes [

	self
		assert: (AstSizeInMemoryVisitor sizeInMemoryFor: aNode includeWhitespace: true)
		equals: (AstSizeInMemoryVisitor sizeInMemoryFor: aNode) + expectedBytes
]

{ #category : 'helpers' }
AstSizeInMemoryVisitorTest >> collectionSize: aCollection [

	^ aCollection sizeInMemory + ((aCollection isMemberOf: OrderedCollection)
		ifTrue: [ (aCollection instVarNamed: #array) sizeInMemory ]
		ifFalse: [ 0 ])
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testBlockAndArrayPunctuation [

	| block array |
	block := OCParser parseExpression: '[:x | { x. x }. x ]'.
	array := block body statements first.
	self assert: block addsWhitespaceSize:
		(self collectionSize: block colons)
		+ (self collectionSize: block body periods)
		+ (self collectionSize: array periods)
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testCascadeAndMessagePositions [

	| cascade positionsSize |
	cascade := OCParser parseExpression: 'target at: key; yourself'.
	positionsSize := cascade messages sum: [ :message |
		(self collectionSize: message keywordsPositions)
			+ (self collectionSize: message selectorNode keywordPositions)
	].
	self assert: cascade addsWhitespaceSize:
		(self collectionSize: cascade semicolons) + positionsSize
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testLiteralValueIsCountedWithoutWhitespaceByDefault [

	| literal expected |
	literal := OCParser parseExpression: '(''hello'')'.
	expected := literal sizeInMemory + literal value sizeInMemory.
	self assert: (AstSizeInMemoryVisitor sizeInMemoryFor: literal) equals: expected.
	self assert: (AstSizeInMemoryVisitor sizeInMemoryFor: literal includeWhitespace: false) equals: expected.
	self assert: (AstSizeInMemoryVisitor new visitNode: literal; result) equals: expected
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testLiteralWithWhitespaceIncludesParenthesesAndSourceText [

	| literal expected |
	literal := OCParser parseExpression: '(''hello'')'.
	expected := literal sizeInMemory + literal value sizeInMemory
		+ literal sourceText sizeInMemory
		+ (self collectionSize: literal parentheses)
		+ literal parentheses first sizeInMemory.
	self assert: (AstSizeInMemoryVisitor newWithWhitespace visitNode: literal; result) equals: expected
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testMethodAndPragmaPositions [

	| method |
	method := OCParser parseMethod: 'example: arg <flag> ^ arg'.
	self assert: method addsWhitespaceSize:
		(self collectionSize: method keywordsPositions)
		+ (self collectionSize: method pragmas first keywordsPositions)
		+ (self collectionSize: method body periods)
]
