"
I measure the size of an AST in bytes. By default I skip formatting metadata.
Set includeWhitespace to true to count parentheses, punctuation and keyword
positions, and separately stored literal source text.
Use newWithWhitespaceAndSource to also count method source, comments, parser
notices and replacement storage, including the sort block and its outer context.
"
Class {
	#name : 'AstSizeInMemoryVisitor',
	#superclass : 'OCProgramNodeVisitor',
	#instVars : [
		'result',
		'includeWhitespace',
		'includeSource'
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

{ #category : 'instance creation' }
AstSizeInMemoryVisitor class >> newWithWhitespaceAndSource [

	^ self newWithWhitespace
		includeSource: true;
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

	"The parser reuses the image's empty array for absent arguments and pragmas."
	aCollection == Array empty ifTrue: [ ^ self ].
	self addObjectSizeToResult: aCollection.
	((aCollection isKindOf: OrderedCollection) or: [ aCollection isKindOf: IdentityDictionary ]) ifTrue: [
		self addObjectSizeToResult: (aCollection instVarNamed: #array)
	].
	(aCollection isMemberOf: SmallDictionary) ifTrue: [
		self addObjectSizeToResult: (aCollection instVarNamed: #keys).
		self addObjectSizeToResult: (aCollection instVarNamed: #values)
	]
]

{ #category : 'measuring' }
AstSizeInMemoryVisitor >> addCommentsSizeToResult: comments [

	self addCollectionSizeToResult: comments.
	comments do: [ :comment |
		self addObjectSizeToResult: comment.
		self addObjectSizeToResult: comment contents
	]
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

	result := result + aTreeNode sizeInMemory.
	self ifIncludeSource: [ self addPropertiesSizeToResultFor: aTreeNode ]
]

{ #category : 'measuring' }
AstSizeInMemoryVisitor >> addNoticesSizeToResult: notices [

	"The parser's warning messages are shared string literals."
	self addCollectionSizeToResult: notices.
	notices do: [ :notice | self addObjectSizeToResult: notice ]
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

{ #category : 'measuring' }
AstSizeInMemoryVisitor >> addPropertiesSizeToResultFor: aNode [

	| notices comments |
	notices := aNode propertyAt: #notices ifAbsent: [ nil ].
	comments := aNode propertyAt: #comments ifAbsent: [ nil ].
	(notices isNil and: [ comments isNil ]) ifTrue: [ ^ self ].

	self addCollectionSizeToResult: (aNode instVarNamed: #properties).
	notices ifNotNil: [ self addNoticesSizeToResult: notices ].
	comments ifNotNil: [ self addCommentsSizeToResult: comments ]
]

{ #category : 'measuring' }
AstSizeInMemoryVisitor >> addSortBlockSizeToResult: aBlock [

	self addObjectSizeToResult: aBlock.
	aBlock outerContext ifNotNil: [ :context |
		"Context>>basicSize reports the active stack depth. The image stores the full frame."
		result := result + (context class byteSizeOfInstanceOfSize: context compiledCode frameSize)
	]
]

{ #category : 'measuring' }
AstSizeInMemoryVisitor >> addSourceSizeToResultFor: aMethodNode [

	aMethodNode source ifNotNil: [ :source | self addObjectSizeToResult: source ].
	(aMethodNode instVarNamed: #replacements) ifNotNil: [ :replacements |
		self addCollectionSizeToResult: replacements.
		replacements sortBlock ifNotNil: [ :block | self addSortBlockSizeToResult: block ]
	].
	(aMethodNode instVarNamed: #nodeReplacements) ifNotNil: [ :nodeReplacements |
		self addCollectionSizeToResult: nodeReplacements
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
AstSizeInMemoryVisitor >> ifIncludeSource: aBlock [

	includeSource ifTrue: aBlock
]

{ #category : 'controlling' }
AstSizeInMemoryVisitor >> ifIncludeWhitespace: aBlock [

	includeWhitespace ifTrue: aBlock
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> includeSource: aBoolean [

	includeSource := aBoolean
]

{ #category : 'accessing' }
AstSizeInMemoryVisitor >> includeWhitespace: aBoolean [

	includeWhitespace := aBoolean
]

{ #category : 'initialization' }
AstSizeInMemoryVisitor >> initialize [

	super initialize.
	result := 0.
	includeWhitespace := false.
	includeSource := false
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
	self ifIncludeWhitespace: [ | sourceText |
		self addParenthesisSizeToResultFor: aLiteralValueNode.
		"Reading #sourceText would reconstruct missing text on demand."
		sourceText := aLiteralValueNode instVarNamed: #sourceText.
		sourceText == aLiteralValueNode value ifFalse: [
			self addValueSizeToResult: sourceText
		]
	].
	self addValueSizeToResult: aLiteralValueNode value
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
		- compilationToContext: specific for compiler
		- bcToASTCache: specific for debugger"

	self addNodeSizeToResult: aMethodNode.
	self ifIncludeWhitespace: [ self addKeywordsPositionsToResultFor: aMethodNode ].
	self ifIncludeSource: [ self addSourceSizeToResultFor: aMethodNode ].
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
