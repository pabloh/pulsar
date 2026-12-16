"
An AstNodeProcessor is a helper class that allows iterating over every node onver an RBParse subtree.

Instance Variables
	block:		<Object>

block
	- xxxxx

"
Class {
	#name : 'AstSizeInMemoryVisitor',
	#superclass : 'OCProgramNodeVisitor',
	#instVars : [
		'result'
	],
	#category : 'Blast-AST-Experiments',
	#package : 'Blast-AST-Experiments'
}

{ #category : 'as yet unclassified' }
AstSizeInMemoryVisitor class >> sizeInMemoryFor: aNodeTree [

	^(self new
		visitNode: aNodeTree)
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

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> initialize [
	result := 0
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> result [
	^ result
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitAnnotationMarkNode: aAnnotationValueNode [

	self addNodeSizeToResult: aAnnotationValueNode.	
	self addCollectionSizeToResult: aAnnotationValueNode arguments.
	
	self addParenthesisSizeToResultFor: aAnnotationValueNode.  "TODO: Count?"
	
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
	self addCollectionSizeToResult: anArrayNode periods.  "TODO: Count?"
	self addParenthesisSizeToResultFor: anArrayNode.  "TODO: Count?"
	
	super visitArrayNode: anArrayNode.
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitAssignmentNode: anAssignmentNode [

	self addNodeSizeToResult: anAssignmentNode.
	
	self addParenthesisSizeToResultFor: anAssignmentNode.  "TODO: Count?"
		
	super visitAssignmentNode: anAssignmentNode.

]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitBlockNode: aBlockNode [ 

	self addNodeSizeToResult: aBlockNode.
	
	self  addCollectionSizeToResult: aBlockNode arguments.
	self addParenthesisSizeToResultFor: aBlockNode.  "TODO: Count?"		
	self addCollectionSizeToResult: aBlockNode colons.  "TODO: Count?"

	
	
	super visitBlockNode: aBlockNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitCascadeNode: aCascadeNode [ 
	
	self addNodeSizeToResult: aCascadeNode.
	
	self addCollectionSizeToResult: aCascadeNode messages.
	self addParenthesisSizeToResultFor: aCascadeNode.  "TODO: Count?"		
	self addCollectionSizeToResult: aCascadeNode semicolons .  "TODO: Count?"
	
	super visitCascadeNode: aCascadeNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitLiteralArrayNode: aRBLiteralArrayNode [ 

	self addNodeSizeToResult: aRBLiteralArrayNode.
	self addCollectionSizeToResult: aRBLiteralArrayNode contents.
	self addParenthesisSizeToResultFor: aRBLiteralArrayNode.  "TODO: Count?"		
	
	super visitLiteralArrayNode: aRBLiteralArrayNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitLiteralValueNode: aLiteralValueNode [

	self addNodeSizeToResult: aLiteralValueNode.
	
	self addParenthesisSizeToResultFor: aLiteralValueNode.  "TODO: Count?"		
	self addValueSizeToResult: aLiteralValueNode sourceText . "TODO: Count?"
	
	self addValueSizeToResult: aLiteralValueNode value.
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitMessageNode: aMessageNode [ 

	self addNodeSizeToResult: aMessageNode.
	
	self addKeywordsPositionsToResultFor: aMessageNode .  "TODO: Count?"
	self addParenthesisSizeToResultFor: aMessageNode .  "TODO: Count?"
	self addCollectionSizeToResult: aMessageNode arguments.

	super visitMessageNode: aMessageNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitMethodNode: aMethodNode [
	"Ignore measuring: 
		- scope: specific for semantic analisys	
		- selector: is a Symbol
		- keywordPositions: TODO: Count?
		- source: because we want to reproduce it
		- replacements and nodeReplacements: specific for refactoring
		- compilationToContext: specific for compiler
		- bcToASTCache: specific for debugger"

	self addNodeSizeToResult: aMethodNode.
	self addKeywordsPositionsToResultFor: aMethodNode.  "TODO: Count?"
	self addCollectionSizeToResult: aMethodNode arguments.
	self addCollectionSizeToResult: aMethodNode pragmas.
	
	super visitMethodNode: aMethodNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitPragmaNode: aPragmaNode [

	self addNodeSizeToResult: aPragmaNode.
	self addCollectionSizeToResult: aPragmaNode arguments.
	self addKeywordsPositionsToResultFor: aPragmaNode.  "TODO: Count?"
	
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

	"NOT keywordsPositions"
	self addCollectionSizeToResult: aSelectorNode keywordPositions.  "TODO: Count?"
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitSequenceNode: aSequenceNode [

	self addNodeSizeToResult: aSequenceNode.
	
	self addCollectionSizeToResult: aSequenceNode  periods. "TODO: Count periods?"
	self addCollectionSizeToResult: aSequenceNode  statements.
	self addCollectionSizeToResult: aSequenceNode  temporaries.
	
	super visitSequenceNode: aSequenceNode 
]

{ #category : 'visiting' }
AstSizeInMemoryVisitor >> visitVariableNode: aVariableNode [

	"Ignore Symbol at 'aVariableNode name' because it should be already at 'Symbol>>SymbolTable'"
	"Ignore variable at 'aVariableNode variable' since is only relevant for Semantic Analisys"
	self addNodeSizeToResult: aVariableNode.
	
	self addParenthesisSizeToResultFor: aVariableNode.  "TODO: Count?"

]
