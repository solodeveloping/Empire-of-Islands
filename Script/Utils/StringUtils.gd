extends Node
class_name StringUtils

static func pop_back(text: String) -> String:
	if text.is_empty():
		return text
	return text.substr(0, text.length() - 1)
