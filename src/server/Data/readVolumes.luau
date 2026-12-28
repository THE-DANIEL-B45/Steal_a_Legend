--!strict
-- Confere os volumes vindos do save ou do cliente. O que faltar ou não valer fica no máximo.
local function read(value: any): number
	if type(value) == "number" and value == value then
		return math.clamp(value, 0, 1)
	end
	return 1
end

return function(raw: any): { music: number, effects: number, ambience: number }
	local source = if type(raw) == "table" then raw else {}
	return { music = read(source.music), effects = read(source.effects), ambience = read(source.ambience) }
end
