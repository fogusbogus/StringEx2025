import Foundation

public extension StringProtocol {
	
	//Private
	
	private func getRange(start: Int, end: Int) -> Range<String.Index> {
		if start > end { return startIndex..<startIndex}
		let start = start < 0 ? 0 : start
		let startPos = self.index(startIndex, offsetBy: start)
		let endPos = self.index(startIndex, offsetBy: end, limitedBy: endIndex) ?? endIndex
		return startPos..<endPos
	}
	
	private func getRange(start: Int, length: Int) -> Range<String.Index> {
		return getRange(start: start, end: start + length)
	}
	
	//Extraction
	
	func extract(start: Int, end: Int) -> String {
		var startPos = self.index(self.startIndex, offsetBy: start)
		if startPos < self.startIndex { startPos = self.startIndex }
		if startPos > self.endIndex {
			return ""
		}
		var endPos = self.index(self.startIndex, offsetBy: end)
		if endPos < self.startIndex || endPos < startPos {
			return ""
		}
		if endPos > self.endIndex { endPos = self.endIndex }
		return String(self[startPos..<endPos])
	}
	
	func extract(start: Int, length: Int = Int.max) -> String {
		guard length > 0 else { return "" }
		let startPos = self.index(self.startIndex, offsetBy: start)
		if startPos > self.endIndex {
			return ""
		}
		var endPos = self.index(startPos, offsetBy: length, limitedBy: self.endIndex) ?? self.endIndex
		if endPos > self.endIndex {
			endPos = self.endIndex
		}
		return String(self[startPos..<endPos])
	}
	
	//Formatted
	
	func left(length: Int) -> String {
		return extract(start: 0, length: length)
	}
	
	func right(length: Int) -> String {
		guard length > 0 else { return "" }
		guard length < count else { return String(self)}
		let startPos = self.index(self.endIndex, offsetBy: -length)
		if startPos < self.startIndex {
			return String(self)
		}
		return String(self[startPos..<self.endIndex])
	}
	
	func padLeft(length: Int) -> String {
		guard self.count < length else { return String(self) }
		return String(repeating: " ", count: length - self.count) + self
	}

	func padRight(length: Int) -> String {
		guard self.count < length else { return String(self) }
		return String(self) + String(repeating: " ", count: length - self.count)
	}
	
	func center(length: Int) -> String {
		guard self.count < length else { return String(self) }
		return String(self).padLeft(length: length - (length - self.count) / 2).padRight(length: length)
	}
	
	func removeAll(_ removeThese: [any StringProtocol], options: String.CompareOptions = .literal) -> String {
		var ret: String = String(self)
		removeThese.forEach { ret = ret.replacingOccurrences(of: $0, with: "", options: options) }
		return ret
	}
	
	private func getFillString(items: [any StringProtocol], spaces: [Int]) -> String {
		guard items.count > 0 else { return "" }
		guard items.count == spaces.count + 1 else { return "" }
		return (0..<items.count).map { idx in
			if idx > 0 {
				return "\(String(repeating: " ", count: spaces[idx-1]))\(items[idx])"
			}
			return "\(items[idx])"
		}.joined()
	}
	
	private func fillToWidth(width: Int) -> String {
		guard self.contains(" ") else { return String(self) }
		guard self.count < width else { return String(self) }
		let items = self.split(separator: " ")
		var spaces: [Int] = Array(repeating: 1, count: items.count - 1)
		var iterator = 0
		while getFillString(items: items, spaces: spaces).count < width {
			spaces[iterator] += 1
			iterator = (iterator + 1) % spaces.count
		}
		return getFillString(items: items, spaces: spaces)
	}
	
	func fill(width: Int, last: Bool = true) -> String {
		guard width > 1 else { return String(self) }
		var ret: [String] = []
		let items = self.replacingOccurrences(of: "\t", with: " ").removeAll(["\r"]).split(separator: "\n")
		(0..<items.count).forEach { idx in
			let item = String(items[idx])
			if last || (!last && idx < items.count - 1) {
				ret.append(item.fillToWidth(width: width))
			}
			else {
				ret.append(item)
			}
		}
		return ret.joined(separator: "\n")
	}
	
	func formParagraph(width: Int) -> String {
		guard width > 1 else { return String(self) }
		let items = self.split(separators: [" ", "\t", "\n", "\r"])
		var ret: [String] = []
		var current = ""
		items.forEach { item in
			let addedLength = current.count + (current.isEmpty ? 0 : 1) + item.count
			if addedLength > width {
				if !current.isEmpty {
					ret.append(current)
					current = item
				} else {
					var text = item
					while text.count >= width {
						ret.append(text.extract(start: 0, end: width))
						text = text.extract(start: width)
					}
					current = text
				}
			} else {
				current += (current.isEmpty ? "" : " ") + item
			}
		}
		if !current.isEmpty {
			ret.append(current)
		}
		return ret.joined(separator: "\n")
	}
	
	private func removeOverlappingRanges(ranges: [Range<String.Index>]) -> [Range<String.Index>] {
		let ranges = ranges.sorted(by: {$0.lowerBound < $1.lowerBound})
		var ret: [Range<String.Index>] = []
		var current = ranges.first
		while current != nil {
			ret.append(current!)
			current = ranges.first(where: {$0.lowerBound >= current!.upperBound})
		}
		return ret
	}
	
	func findAll(items: [any StringProtocol], options: String.CompareOptions = .literal, invert: Bool = false) -> [Range<String.Index>] {
		let filteredItems = items.filter {self.contains([$0], options: options)}
		var ret: [Range<String.Index>] = []
		filteredItems.forEach { item in
			var currentRange = startIndex..<endIndex
			
			while let found = self.range(of: item, options: options, range: currentRange) {
				ret.append(found)
				currentRange = found.upperBound..<endIndex
			}
		}
		ret = ret.sorted(by: {$0.lowerBound < $1.lowerBound})
		if invert && ret.count > 0 {
			ret = removeOverlappingRanges(ranges: ret)
			var currentPos = startIndex
			var inverse: [Range<String.Index>] = []
			ret.forEach { range in
				if range.lowerBound != currentPos {
					inverse.append(currentPos..<range.lowerBound)
				}
				currentPos = range.upperBound
			}
			if currentPos != endIndex {
				inverse.append(currentPos..<endIndex)
			}
			return inverse
		}
		return ret
	}
	
	func split(separators: [any StringProtocol], options: String.CompareOptions = .literal) -> [String] {
		let splits: [Range<String.Index>] = findAll(items: separators, options: options, invert: true)
		return splits.map {String(self[$0])}
	}
	
	func index(_ count: Int) -> String.Index? {
		return String(self).index(startIndex, offsetBy: count, limitedBy: endIndex)
	}
	
	func between(_ lower: [any StringProtocol], _ upper: [any StringProtocol], options: String.CompareOptions = .literal, allIfMissing: Bool = false) -> String {
		if contains(lower, options: options) && contains(upper, options: options) {
			return after(lower, options: options).before(upper, options: options)
		}
		return allIfMissing ? String(self) : ""
	}
	
	func between(_ lower: any StringProtocol, _ upper: [any StringProtocol], options: String.CompareOptions = .literal, allIfMissing: Bool = false) -> String {
		return between([lower], upper, options: options, allIfMissing: allIfMissing)
	}
	
	func between(_ lower: any StringProtocol, _ upper: any StringProtocol, options: String.CompareOptions = .literal, allIfMissing: Bool = false) -> String {
		return between([lower], [upper], options: options, allIfMissing: allIfMissing)
	}
	
	func between(_ lower: [any StringProtocol], _ upper: any StringProtocol, options: String.CompareOptions = .literal, allIfMissing: Bool = false) -> String {
		return between(lower, [upper], options: options, allIfMissing: allIfMissing)
	}
	
	//Logical
	
	func isOneOf(_ items: [any StringProtocol], options: String.CompareOptions = .literal) -> Bool {
		return items.first(where: {$0.compare(self, options: options) == .orderedSame}) != nil
	}
	
	//Extraction
	
	func after(_ this: any StringProtocol, index: String.Index? = nil, options: String.CompareOptions = .literal, allIfMissing: Bool? = false) -> String {
		return after([this], index: index, options: options, allIfMissing: allIfMissing)
	}
	func after(_ anyOfThese: [any StringProtocol], index: String.Index? = nil, options: String.CompareOptions = .literal, allIfMissing: Bool? = false) -> String {
		let allIfMissing = allIfMissing ?? false
		let index = index ?? startIndex
		let searchRange = index..<endIndex
		if let range = anyOfThese.compactMap({ str in
			return String(self).range(of: str, options: options, range: searchRange)
		}).sorted(by: {$0.upperBound > $1.upperBound}).first {
			return String(self[range.upperBound..<self.endIndex])
		}
		return allIfMissing ? String(self) : ""
	}
	func before(_ this: any StringProtocol, index: String.Index? = nil, options: String.CompareOptions = .literal, allIfMissing: Bool? = false) -> String {
		return before([this], index: index, options: options, allIfMissing: allIfMissing)
	}
	func before(_ anyOfThese: [any StringProtocol], index: String.Index? = nil, options: String.CompareOptions = .literal, allIfMissing: Bool? = false) -> String {
		let allIfMissing = allIfMissing ?? false
		let index = index ?? endIndex
		let searchRange = startIndex..<index
		if let range = anyOfThese.compactMap({ str in
			return String(self).range(of: str, options: options, range: searchRange)
		}).sorted(by: {$0.lowerBound < $1.lowerBound}).first {
			return String(self[startIndex..<range.lowerBound])
		}
		return allIfMissing ? String(self) : ""
	}
	
	func contains(_ anyOfThese: [any StringProtocol], options: String.CompareOptions = .literal) -> Bool {
		return anyOfThese.contains { item in
			return String(self).range(of: item, options: options) != nil
		}
	}
	
	func keep(_ charsIn: any StringProtocol, options: String.CompareOptions = .literal) -> String {
		let chrs = Array(charsIn)
		return String(self.filter {chrs.contains($0, options: options)})
	}
	
	func keep(_ charsIn: [Character], options: String.CompareOptions = .literal) -> String {
		return String(self.filter {charsIn.contains($0, options: options)})
	}
	
	func keepNumeric(options: [KeepNumericOptions] = []) -> String {
		var keepFilter = "1234567890"
		if !options.contains(.noDecimalPoint) { keepFilter += "." }
		if !options.contains(.noNegativeSymbol) { keepFilter += "-" }
		let ret = String(self).keep(keepFilter)
		if options.contains(.trim) {
			return ret.trim()
		}
		return ret
	}
	
	func trim() -> String {
		return String(self).trimmingCharacters(in: .whitespacesAndNewlines)
	}
	
	var isEmptyOrWhitespace: Bool {
		self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
	}
	
	//Implies
	
	func implies(_ other: any StringProtocol) -> Bool {
		return self.localizedCaseInsensitiveCompare(other) == .orderedSame
	}
	
	func impliesAny(_ others: [any StringProtocol]) -> Bool {
		return others.contains {$0.implies(self)}
	}
	
	func impliesAny(_ others: (any StringProtocol)...) -> Bool {
		return others.contains {$0.implies(self)}
	}
	
	func containsImplied(_ other: any StringProtocol) -> Bool {
		return self.localizedCaseInsensitiveContains(other)
	}
	
	func containsAnyImplied(_ others: [any StringProtocol]) -> Bool {
		return others.contains {self.containsImplied($0)}
	}
	
	func containsAnyImplied(_ others: (any StringProtocol)...) -> Bool {
		return others.contains {self.containsImplied($0)}
	}
	
	func hasPrefixImplied(_ other: any StringProtocol) -> Bool {
		guard self.count >= other.count else { return false }
		return self.left(length: other.count).implies(other)
	}
	
	func hasPrefixAnyImplied(_ others: [any StringProtocol]) -> Bool {
		return others.contains {self.hasPrefixImplied($0)}
	}
	
	func hasPrefixAnyImplied(_ others: (any StringProtocol)...) -> Bool {
		return others.contains {self.hasPrefixImplied($0)}
	}
	
	func hasSuffixImplied(_ other: any StringProtocol) -> Bool {
		guard self.count >= other.count else { return false }
		return self.right(length: other.count).implies(other)
	}
	
	func hasSuffixAnyImplied(_ others: [any StringProtocol]) -> Bool {
		return others.contains {self.hasSuffixImplied($0)}
	}
	
	func hasSuffixAnyImplied(_ others: (any StringProtocol)...) -> Bool {
		return others.contains {self.hasSuffixImplied($0)}
	}
	
}

public enum KeepNumericOptions {
	case noDecimalPoint, noNegativeSymbol, trim
}

public extension Array where Element == Character {
	func contains(_ value: Character, options: String.CompareOptions = .literal) -> Bool {
		return String(self).contains([String(value)], options: options)
	}
}

public extension Array where Element : StringProtocol {
	//Joinery
	
	func joined(separator: any StringProtocol, final: (any StringProtocol)? = nil) -> String {
		guard count > 1 else { return String(self.first ?? "") }
		guard count > 2 else { return "\(self.first!)\(final ?? separator)\(self.last!)"}
		return "\((0..<count-1).map {String(self[$0])}.joined(separator: separator))\(final ?? separator)\(self.last!)"
	}

}
