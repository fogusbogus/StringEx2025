//
//  Dictionaries.swift
//  StringExtensions
//
//  Created by Matt Hogg on 11/08/2025.
//

import Foundation

public extension Dictionary where Key : StringProtocol {
	func matchKey(_ key: any StringProtocol) -> String {
		if let found = self.keys.first(where: {$0.localizedCaseInsensitiveCompare(key) == .orderedSame}) {
			return String(found)
		}
		return String(key)
	}
}
