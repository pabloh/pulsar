"
An AstNodeProcessor is a helper class that allows iterating over every node onver an RBParse subtree.

Instance Variables
	block:		<Object>

block
	- xxxxx

"
Class {
	#name : 'AstNodeProcessor',
	#superclass : 'OCProgramNodeVisitor',
	#instVars : [
		'block'
	],
	#category : 'Blast-AST-Experiments',
	#package : 'Blast-AST-Experiments'
}

{ #category : 'transform' }
AstNodeProcessor class >> clearComments: aNodeTree [ 

	self forEachNodeAt: aNodeTree do: [ :aNode | aNode comments: nil ] .
]

{ #category : 'transform' }
AstNodeProcessor class >> clearProperties: aNodeTree [
	"Remove comments and notices"
	self forEachNodeAt: aNodeTree do: [ :aNode |
		aNode removeProperty: #comments ifAbsent: [ ].
		aNode removeProperty: #notices ifAbsent: [ ]
	].

]

{ #category : 'iterating' }
AstNodeProcessor class >> collectNodesThat: aCondition at: aNodeTree [
	| result |
	result := IdentitySet new.
	
	self forEachNodeThat: aCondition at: aNodeTree do: [:aNode | result add: aNode ] .
			
	^ result
]

{ #category : 'iterating' }
AstNodeProcessor class >> countNodesThat: aCondition at: aNodeTree [
	| result |
	result := 0.
	
	self forEachNodeThat: aCondition at: aNodeTree do: [ result := result + 1 ].
		
	^ result
]

{ #category : 'iterating' }
AstNodeProcessor class >> forEachNodeAt: aNodeTree do: aBlock [

	self new
		block: aBlock;
		visitNode: aNodeTree.
]

{ #category : 'iterating' }
AstNodeProcessor class >> forEachNodeThat: aCondition at: aNodeTree do: aBlock [

	self forEachNodeAt: aNodeTree do: [:aNode | 
		(aCondition value: aNode) ifTrue:  [ aBlock cull: aNode ]
	].
]

{ #category : 'iterating' }
AstNodeProcessor class >> iterateOver: aNodeTree with: aBlock [

	self forEachNodeAt: aNodeTree do: aBlock.
]

{ #category : 'accessing' }
AstNodeProcessor >> block [
	^ block
]

{ #category : 'accessing' }
AstNodeProcessor >> block: anObject [
	block := anObject
]

{ #category : 'processing' }
AstNodeProcessor >> process: aNode [
	block cull: aNode
]

{ #category : 'visiting' }
AstNodeProcessor >> visitAnnotationMarkNode: aAnnotationValueNode [
	self process: aAnnotationValueNode.
	super visitAnnotationMarkNode: aAnnotationValueNode.
]

{ #category : 'visiting' }
AstNodeProcessor >> visitArrayNode: anArrayNode [
	self process: anArrayNode.
	super visitArrayNode: anArrayNode.
]

{ #category : 'visiting' }
AstNodeProcessor >> visitAssignmentNode: anAssignmentNode [

	self process: anAssignmentNode.
	super visitAssignmentNode: anAssignmentNode.
]

{ #category : 'visiting' }
AstNodeProcessor >> visitBlockNode: aBlockNode [ 

	self process: aBlockNode.
	super visitBlockNode: aBlockNode 
]

{ #category : 'visiting' }
AstNodeProcessor >> visitCascadeNode: aCascadeNode [ 
	self process: aCascadeNode.
	super visitCascadeNode: aCascadeNode 
]

{ #category : 'visiting' }
AstNodeProcessor >> visitEnglobingErrorNode: anErrorNode [

	self process: anErrorNode.
	super visitEnglobingErrorNode: anErrorNode
]

{ #category : 'visiting' }
AstNodeProcessor >> visitLiteralArrayNode: aRBLiteralArrayNode [ 
	self process: aRBLiteralArrayNode.
	super visitLiteralArrayNode: aRBLiteralArrayNode 
]

{ #category : 'visiting' }
AstNodeProcessor >> visitLiteralValueNode: aLiteralValueNode [
	self process: aLiteralValueNode.

]

{ #category : 'visiting' }
AstNodeProcessor >> visitMessageNode: aMessageNode [ 
	self process: aMessageNode.
	super visitMessageNode: aMessageNode 
]

{ #category : 'visiting' }
AstNodeProcessor >> visitMethodNode: aMethodNode [ 
	self process: aMethodNode.
	super visitMethodNode: aMethodNode 
]

{ #category : 'visiting' }
AstNodeProcessor >> visitParseErrorNode: anErrorNode [

	self process: anErrorNode
]

{ #category : 'visiting' }
AstNodeProcessor >> visitPragmaNode: aPragmaNode [
	self process: aPragmaNode.
	super visitPragmaNode: aPragmaNode
]

{ #category : 'visiting' }
AstNodeProcessor >> visitReturnNode: aReturnNode [ 
	self process: aReturnNode.
	super visitReturnNode: aReturnNode 
]

{ #category : 'visiting' }
AstNodeProcessor >> visitSelectorNode: aSelectorNode [

	self process: aSelectorNode
]

{ #category : 'visiting' }
AstNodeProcessor >> visitSequenceNode: aSequenceNode [ 
	self process: aSequenceNode.
	
	super visitSequenceNode: aSequenceNode 

]

{ #category : 'visiting' }
AstNodeProcessor >> visitVariableNode: aVariableNode [
	self process: aVariableNode.

]
