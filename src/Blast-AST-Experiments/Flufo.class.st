"
A Flufo is dummy class used for experiments.

Instance Variables
	baz:		<Object>
	ber:		<Object>
	biz:		<Object>
	foo:		<Object>

baz
	- xxxxx

ber
	- xxxxx

biz
	- xxxxx

foo
	- xxxxx

"
Class {
	#name : 'Flufo',
	#superclass : 'Object',
	#instVars : [
		'biz',
		'foo',
		'ber',
		'baz'
	],
	#category : 'Blast-AST-Experiments',
	#package : 'Blast-AST-Experiments'
}

{ #category : 'as yet unclassified' }
Flufo class >> qux [

'class side method'
]

{ #category : 'as yet unclassified' }
Flufo >> arr [
	|a b c|
	
	a := { 2 . 4. 3 . }.
	b := #[23 35 53 53 23 35 53 53 23 35 53 53 23 35 53 53 71 75 71 75 71 75 71 75].
	c := #('pepe' 'pepo' ('pepe' ('pepe' 'pipo'))).
		
	^ a + b+c.
]

{ #category : 'as yet unclassified' }
Flufo >> bar [
	|var|
		
	var :=  Symbol allSymbols size + Smalltalk globals count + biz.
	
	^   var 
]

{ #category : 'as yet unclassified' }
Flufo >> foo [
	"esto es un comentario en un metodo"
	|var bir|
	
	bir := 'asdas'.
	var := [ [ 3 + 24 + 1.0 + 322s4 ] value + [ Symbol allSymbols size + 1 ] ] value + ([ 'aaa' ] value ).

	^ baz +  var "comentario".
]

{ #category : 'as yet unclassified' }
Flufo >> foo: arg1 bar: arg2 [
	"esto es un comentario en un metodo"

	|temp|
	
	temp := 1.

	^ temp + 3 + 4 + 1.0 "comentario".
]

{ #category : 'as yet unclassified' }
Flufo >> foo: arg1 bar: arg2 qux: arg3 [
	"esto es un comentario en un metodo"

	|temp|
	
	temp := 1.

	^ [ temp + 3 + 4 + 1.0 "comentario" ] value + [ 66 ] value.
]

{ #category : 'as yet unclassified' }
Flufo >> initialize [
	foo := 1.
	
]

{ #category : 'as yet unclassified' }
Flufo >> python [
	^ monty
]
