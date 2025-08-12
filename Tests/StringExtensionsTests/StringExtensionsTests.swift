import Testing
@testable import StringExtensions

@Test func centerText() async throws {
	#expect("Fred".center(length: 10) == "   Fred   ")
	#expect("Fred".center(length: 11) == "    Fred   ")
	#expect("Fred".center(length: 12) == "    Fred    ")
	
	#expect("Fred".center(length: 4) == "Fred")
	#expect("Fred".center(length: 2) == "Fred")
}

@Test func rightText() async throws {
	#expect("Fred".right(length: 2) == "ed")
	#expect("Fred".right(length: 5) == "Fred")
	#expect("Fred".right(length: -1) == "")
}

@Test func extract() async throws {
	#expect("Fred".extract(start:0, length: 2) == "Fr")
	#expect("Fred".extract(start:0, length: 4) == "Fred")
	#expect("Fred".extract(start:0, length: 5) == "Fred")
	#expect("Fred".extract(start:1, length: 4) == "red")
}

@Test func after() async throws {
	#expect("This*is*a*test".after("*") == "is*a*test")
	#expect("This*is*a*test".after("is") == "*is*a*test")
	#expect("This*is*a*test".after("t") == "est")
	#expect("This*is*a*test".after("t", options: .caseInsensitive) == "his*is*a*test")
	#expect("This*is*a*test".after("t", options: .caseInsensitive) == "his*is*a*test")
	#expect("This*is*a*test".after("x", allIfMissing: true) == "This*is*a*test")
}

@Test func before() async throws {
	#expect("This*is*a*test".before("*") == "This")
	#expect("This*is*a*test".before("is") == "Th")
	#expect("This*is*a*test".before("t") == "This*is*a*")
	#expect("This*is*a*test".before("t", options: .caseInsensitive) == "")
	#expect("This*is*a*test".before("x", allIfMissing: true) == "This*is*a*test")
}

@Test func keep() async throws {
	#expect("This is a test".keep("T") == "T")
	#expect("This is a test".keep("T", options: .caseInsensitive) == "Ttt")
}

@Test func keepNumeric() async throws {
	#expect("Some numbers 1234".keepNumeric() == "1234")
	#expect("Some numbers 1234.5".keepNumeric(options: [.noDecimalPoint]) == "12345")
	#expect("Some numbers 1234.5".keepNumeric() == "1234.5")
	#expect("Some numbers 1234.5-".keepNumeric() == "1234.5-")
	#expect("Some numbers -1234.5-".keepNumeric() == "-1234.5-")
	#expect("Some numbers -1234.5-".keepNumeric(options: [.noDecimalPoint, .noNegativeSymbol]) == "12345")
}

@Test func between() async throws {
	#expect("<tag>This is some data</tag>".between("<tag>", "</tag>", options: .caseInsensitive) == "This is some data")
	#expect("<tag>This is some data</tag>".between("<Tag>", "</tag>", options: .caseInsensitive) == "This is some data")
	#expect("<tag>This is some data</tag>".between(["<Tag>", ">"], "</tag>", options: .caseInsensitive) == "This is some data")
	#expect("<tag>This is some data</tag>".between(["<Tag>", ">"], ["<", "</tag>"], options: .caseInsensitive) == "This is some data")
	#expect("<tag />".between(["<Tag>", ">", "<tag "], ["<", "</tag>", "/>"], options: .caseInsensitive) == "")
}

@Test func dictionaryKey() async throws {
	let dict : [String:String] = [
		"test":"test", "caseleSS":"caseless"
	]
	
	#expect(dict.matchKey("TEST") == "test")
	#expect(dict.matchKey("test") == "test")
	#expect(dict.matchKey("CAseLEss") == "caseleSS")
	#expect(dict.matchKey("caseless") == "caseleSS")
	#expect(dict.matchKey("NewKey") == "NewKey")
}

@Test func fill() async throws {
	let sentence = "This sentence should\njustify fully on\neach line except\nthe final unless\nspecified."
	print(sentence.fill(width: 20, last: true))
}

@Test func splits() async throws {
	let sentence = "This sentence should\njustify fully on\neach line except\nthe final unless\nspecified."
	let expected = ["This", "sentence", "should", "justify", "fully", "on", "each", "line", "except", "the", "final", "unless", "specified."]
	#expect(sentence.split(separators: [" ", "\t", "\n"]) == expected)
}

@Test func formParagraph() async throws {
	let sentence = "This sentence should\njustify fully on\neach line except\nthe final unless\nspecified."
	let expected = "This sentence should\njustify   fully   on\neach line except the\nfinal         unless\nspecified."
	#expect(sentence.formParagraph(width: 20).fill(width: 20) == expected)
}

@Test func joined() async throws {
	#expect(["This", "is", "a", "test"].joined(separator: " ", final: "-") == "This is a-test")
	#expect(["This"].joined(separator: " ", final: "-") == "This")
	#expect(["This", "is"].joined(separator: " ", final: "-") == "This-is")
}
