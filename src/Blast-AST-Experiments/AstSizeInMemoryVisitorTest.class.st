Class {
	#name : 'AstSizeInMemoryVisitorTest',
	#superclass : 'TestCase',
	#category : 'Blast-AST-Experiments-Tests',
	#package : 'Blast-AST-Experiments',
	#tag : 'Tests'
}

{ #category : 'helpers' }
AstSizeInMemoryVisitorTest >> assert: aMethod addsSourceSize: expectedBytes [

	self
		assert: (AstSizeInMemoryVisitor newWithWhitespaceAndSource
			visitNode: aMethod;
			result)
		equals: (AstSizeInMemoryVisitor sizeInMemoryFor: aMethod includeWhitespace: true) + expectedBytes
]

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

{ #category : 'helpers' }
AstSizeInMemoryVisitorTest >> noticesAndPropertiesSizeFor: aNode [

	| properties |
	properties := aNode instVarNamed: #properties.
	^ properties sizeInMemory
		+ (properties instVarNamed: #keys) sizeInMemory
		+ (properties instVarNamed: #values) sizeInMemory
		+ (self collectionSize: aNode notices)
		+ (aNode notices sum: #sizeInMemory)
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
AstSizeInMemoryVisitorTest >> testCommentsOnMethodAndNestedBlock [

	| method block expected |
	method := OCParser parseMethod: 'example "first" "second" ^ [ "nested" nil ]'.
	method clearReplacements; clearNodeReplacements.
	block := method body statements first value.
	self assert: method comments size equals: 2.
	self assert: block comments size equals: 1.

	expected := method source sizeInMemory.
	{ method. block } do: [ :node | | properties |
		properties := node instVarNamed: #properties.
		expected := expected + properties sizeInMemory
			+ (properties instVarNamed: #keys) sizeInMemory
			+ (properties instVarNamed: #values) sizeInMemory
			+ node comments sizeInMemory.
		node comments do: [ :comment |
			expected := expected + comment sizeInMemory + comment contents sizeInMemory
		]
	].
	self assert: method addsSourceSize: expected
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testLiteralSourceTextIsCountedByIdentity [

	| value literal |
	value := 'hello'.
	literal := OCLiteralValueNode value: value start: 1 stop: 5 source: value.
	self assert: literal addsWhitespaceSize: 0.

	literal := OCLiteralValueNode value: value start: 1 stop: 5 source: value copy.
	self assert: literal addsWhitespaceSize: value sizeInMemory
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
	literal := OCParser parseExpression: '(16rFF)'.
	expected := literal sizeInMemory + literal value sizeInMemory
		+ literal sourceText sizeInMemory
		+ (self collectionSize: literal parentheses)
		+ literal parentheses first sizeInMemory.
	self assert: (AstSizeInMemoryVisitor newWithWhitespace visitNode: literal; result) equals: expected
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testLiteralWithoutStoredSourceText [

	| literal |
	literal := OCParser parseExpression: '''hello'''.
	self assert: (literal instVarNamed: #sourceText) isNil.
	self assert: literal addsWhitespaceSize: 0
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

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testMethodSourceIsCountedOnceWhenPresent [

	| method |
	method := OCParser parseMethod: 'example: arg ^ (arg + 1) squared'.
	method clearReplacements; clearNodeReplacements.
	self assert: method addsSourceSize: method source sizeInMemory.

	method source: nil.
	self assert: method addsSourceSize: 0
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testNoticesAndCommentsSharePropertyStorage [

	| method comment |
	method := OCParser parseMethod: 'example "comment" ^ 1'.
	method clearReplacements; clearNodeReplacements.
	method addWarning: 'Warning'.
	comment := method comments first.
	self assert: method addsSourceSize: method source sizeInMemory
		+ (self noticesAndPropertiesSizeFor: method)
		+ method comments sizeInMemory + comment sizeInMemory + comment contents sizeInMemory
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testNoticesAreCountedOnlyWithSource [

	| node |
	node := OCParser parseExpression: 'x'.
	node addWarning: 'First warning'.
	node addWarning: 'Second warning'.
	self assert: (AstSizeInMemoryVisitor sizeInMemoryFor: node) equals: node sizeInMemory.
	self assert: node addsWhitespaceSize: 0.
	self assert: node addsSourceSize: (self noticesAndPropertiesSizeFor: node)
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testOnlySharedEmptyArrayIsSkipped [

	| visitor emptyArray |
	visitor := AstSizeInMemoryVisitor new.
	visitor addCollectionSizeToResult: Array empty.
	self assert: visitor result equals: 0.

	emptyArray := Array new: 0.
	visitor addCollectionSizeToResult: emptyArray.
	self assert: visitor result equals: emptyArray sizeInMemory
]

{ #category : 'tests' }
AstSizeInMemoryVisitorTest >> testReplacementCollectionsAndBackingArrays [

	| method replacements nodeReplacements replacementsSize nodeReplacementsSize |
	method := OCParser parseMethod: 'example ^ nil'.
	method source: nil.
	replacements := method instVarNamed: #replacements.
	nodeReplacements := method instVarNamed: #nodeReplacements.
	replacementsSize := replacements sizeInMemory
		+ (replacements instVarNamed: #array) sizeInMemory
		+ replacements sortBlock sizeInMemory
		+ (Context byteSizeOfInstanceOfSize: (OCMethodNode >> #initialize) frameSize).
	nodeReplacementsSize := nodeReplacements sizeInMemory + nodeReplacements array sizeInMemory.

	self assert: method addsSourceSize: replacementsSize + nodeReplacementsSize.
	method clearReplacements.
	self assert: method addsSourceSize: nodeReplacementsSize.
	method clearNodeReplacements.
	self assert: method addsSourceSize: 0
]
