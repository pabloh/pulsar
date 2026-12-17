"
I measure the size of an AST in bytes. By default I skip formatting metadata.
Set includeWhitespace to true to count parentheses, punctuation and keyword
positions, and the source text of literals.
"
Class {
	#name : 'AstSizeInMemoryVisitor',
	#superclass : 'OCProgramNodeVisitor',
	#instVars : [
		'result',
		'includeWhitespace'
	],
	#category : 'Blast-AST-Experiments',
	#package : 'Blast-AST-Experiments'
}

{ #category : 'instance creation' }
AstSizeInMemoryVisitor class >> newWithWhitespace [

	^ self new
		includeWhitespace: true;
		yourself
]

{ #category : 'measuring' }
AstSizeInMemoryVisitor class >> sizeInMemoryFor: aNodeTree [

	^ self sizeInMemoryFor: aNodeTree includeWhitespace: false
]

{ #category : 'measuring' }
AstSizeInMemoryVisitor class >> sizeInMemoryFor: aNodeTree includeWhitespace: aBoolean [

	^ self new
		includeWhitespace: aBoolean;
		visitNode: aNodeTree;
		result
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> addCollectionSizeToResult: aCollection [

	result := result + aCollection sizeInMemory
		+ ((aCollection isMemberOf: OrderedCollection) 
			ifTrue: [ (aCollection  instVarNamed: #array) sizeInMemory ] ifFalse: 0)
		+ ((aCollection isMemberOf: SmallDictionary) 
			ifTrue: [ (aCollection  instVarNamed: #keys) sizeInMemory 
						+ (aCollection  instVarNamed: #values) sizeInMemory ]
			ifFalse: 0)
	
	
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> addKeywordsPositionsToResultFor: aNode [
	|aKeywordsPositions|

	aKeywordsPositions := aNode instVarNamed: #keywordsPositions. 

	aKeywordsPositions ifNotNil: [ 
		self addCollectionSizeToResult: aKeywordsPositions.
	]
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> addNodeSizeToResult: aTreeNode [

	result := result + aTreeNode sizeInMemory
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> addObjectSizeToResult: aTreeNode [
	result := result + aTreeNode sizeInMemory 
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> addParenthesisSizeToResultFor: aNode [
	|aParenthesisList|
	
	aParenthesisList := aNode instVarNamed: #parentheses. 
	
	aParenthesisList ifNotNil: [ 
		self addCollectionSizeToResult: aParenthesisList.
		aParenthesisList do: [ :anInterval |  self addObjectSizeToResult: anInterval ].
	]
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> addValueSizeToResult:  aValue [
	
	result := result + 
		"Symbols, boolean and undefined (nil) are a special case" 
	        ((aValue isSymbol or: [ (aValue isKindOf: Boolean) or: [ aValue isNil ]]) 
		       ifTrue: 0  ifFalse: [ aValue sizeInMemory ])
]

{ #category : 'controlling' }
AstSizeInMemoryVisitor >> ifIncludeWhitespace: aBlock [

	includeWhitespace ifTrue: aBlock
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> includeWhitespace: aBoolean [

	includeWhitespace := aBoolean
]

{ #category : 'initialization' }
AstSizeInMemoryVisitor >> initialize [

	super initialize.
	result := 0.
	includeWhitespace := false
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> result [
	^ result
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitAnnotationMarkNode: aAnnotationValueNode [

	self addNodeSizeToResult: aAnnotationValueNode.	
	self addCollectionSizeToResult: aAnnotationValueNode arguments.
	self ifIncludeWhitespace: [ self addParenthesisSizeToResultFor: aAnnotationValueNode ].
	
	"NOT IMPLEMENTED: super visitAnnotationMarkNode: aAnnotationValueNode."
	(aAnnotationValueNode isCascaded not or: [ aAnnotationValueNode isFirstCascaded ])
		ifTrue: [ self visitNode: aAnnotationValueNode receiver ].
	
	self visitNode: aAnnotationValueNode selector.
	aAnnotationValueNode arguments do: [ :each | self visitNode: each ]
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitArrayNode: anArrayNode [

	self addNodeSizeToResult: anArrayNode.
	
	self addCollectionSizeToResult: anArrayNode statements.
	self ifIncludeWhitespace: [
		self addCollectionSizeToResult: anArrayNode periods.
		self addParenthesisSizeToResultFor: anArrayNode
	].
	
	super visitArrayNode: anArrayNode.
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitAssignmentNode: anAssignmentNode [

	self addNodeSizeToResult: anAssignmentNode.
	self ifIncludeWhitespace: [ self addParenthesisSizeToResultFor: anAssignmentNode ].

	super visitAssignmentNode: anAssignmentNode.

]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitBlockNode: aBlockNode [ 

	self addNodeSizeToResult: aBlockNode.
	
	self addCollectionSizeToResult: aBlockNode arguments.
	self ifIncludeWhitespace: [
		self addParenthesisSizeToResultFor: aBlockNode.
		self addCollectionSizeToResult: aBlockNode colons
	].
	
	super visitBlockNode: aBlockNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitCascadeNode: aCascadeNode [ 
	
	self addNodeSizeToResult: aCascadeNode.
	
	self addCollectionSizeToResult: aCascadeNode messages.
	self ifIncludeWhitespace: [
		self addParenthesisSizeToResultFor: aCascadeNode.
		self addCollectionSizeToResult: aCascadeNode semicolons
	].
	
	super visitCascadeNode: aCascadeNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitLiteralArrayNode: aRBLiteralArrayNode [ 

	self addNodeSizeToResult: aRBLiteralArrayNode.
	self addCollectionSizeToResult: aRBLiteralArrayNode contents.
	self ifIncludeWhitespace: [ self addParenthesisSizeToResultFor: aRBLiteralArrayNode ].
	
	super visitLiteralArrayNode: aRBLiteralArrayNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitLiteralValueNode: aLiteralValueNode [

	self addNodeSizeToResult: aLiteralValueNode.
	
	self ifIncludeWhitespace: [
		self addParenthesisSizeToResultFor: aLiteralValueNode.
		self addValueSizeToResult: aLiteralValueNode sourceText
	].
	
	self addValueSizeToResult: aLiteralValueNode value.
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitMessageNode: aMessageNode [ 

	self addNodeSizeToResult: aMessageNode.
	
	self ifIncludeWhitespace: [
		self addKeywordsPositionsToResultFor: aMessageNode.
		self addParenthesisSizeToResultFor: aMessageNode
	].
	self addCollectionSizeToResult: aMessageNode arguments.

	super visitMessageNode: aMessageNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitMethodNode: aMethodNode [
	"Ignore measuring: 
		- scope: specific for semantic analisys	
		- selector: is a Symbol
		- source: because we want to reproduce it
		- replacements and nodeReplacements: specific for refactoring
		- compilationToContext: specific for compiler
		- bcToASTCache: specific for debugger"

	self addNodeSizeToResult: aMethodNode.
	self ifIncludeWhitespace: [ self addKeywordsPositionsToResultFor: aMethodNode ].
	self addCollectionSizeToResult: aMethodNode arguments.
	self addCollectionSizeToResult: aMethodNode pragmas.
	
	super visitMethodNode: aMethodNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitPragmaNode: aPragmaNode [

	self addNodeSizeToResult: aPragmaNode.
	self addCollectionSizeToResult: aPragmaNode arguments.
	self ifIncludeWhitespace: [ self addKeywordsPositionsToResultFor: aPragmaNode ].
	
	super visitPragmaNode: aPragmaNode
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitReturnNode: aReturnNode [ 

	self addNodeSizeToResult: aReturnNode.	
	super visitReturnNode: aReturnNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitSelectorNode: aSelectorNode [

	"Ignore 'measuredSize value' since is a Symbol"
	self addNodeSizeToResult:  aSelectorNode.

	self ifIncludeWhitespace: [ self addCollectionSizeToResult: aSelectorNode keywordPositions ]
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitSequenceNode: aSequenceNode [

	self addNodeSizeToResult: aSequenceNode.
	
	self ifIncludeWhitespace: [ self addCollectionSizeToResult: aSequenceNode periods ].
	self addCollectionSizeToResult: aSequenceNode  statements.
	self addCollectionSizeToResult: aSequenceNode  temporaries.
	
	super visitSequenceNode: aSequenceNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitVariableNode: aVariableNode [

	"Ignore Symbol at 'aVariableNode name' because it should be already at 'Symbol>>SymbolTable'"
	"Ignore variable at 'aVariableNode variable' since is only relevant for Semantic Analisys"
	self addNodeSizeToResult: aVariableNode.
	self ifIncludeWhitespace: [ self addParenthesisSizeToResultFor: aVariableNode ]
]
