Class {
	#name : 'AstNodeProcessorTest',
	#superclass : 'TestCase',
	#category : 'Blast-AST-Experiments-Tests',
	#package : 'Blast-AST-Experiments',
	#tag : 'Tests'
}

{ #category : 'tests' }
AstNodeProcessorTest >> testClearProperties [

	| method block selector |
	method := OCParser parseMethod: 'example "outer" ^ [ "nested" self yourself ]'.
	block := method body statements first value.
	selector := block body statements first selectorNode.
	self assert: method comments size equals: 1.
	self assert: block comments size equals: 1.
	method addWarning: 'Method warning'.
	block addWarning: 'Block warning'.
	selector addWarning: 'Selector warning'.
	block propertyAt: #custom put: 42.

	AstNodeProcessor clearProperties: method.

	{ method. block. selector } do: [ :node |
		self deny: (node hasProperty: #comments).
		self deny: (node hasProperty: #notices)
	].
	self assert: (block propertyAt: #custom) equals: 42
]
