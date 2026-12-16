"
I check the human-readable format that RiDatePrinter gives to the dates shown in the commit list of Rita.
"
Class {
	#name : 'RiDatePrinterTest',
	#superclass : 'TestCase',
	#category : 'Rita-Model-Tests-Model',
	#package : 'Rita-Model-Tests',
	#tag : 'Model'
}

{ #category : 'tests' }
RiDatePrinterTest >> testStringForPrintsDayMonthNameAndShortYear [

	self assert: (RiDatePrinter new stringFor: (Date year: 2024 month: 3 day: 7)) equals: '7 Mar 24'
]
