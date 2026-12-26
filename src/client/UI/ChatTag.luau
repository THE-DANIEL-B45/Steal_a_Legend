--!strict
-- Etiqueta VIP dourada antes do nome no chat.
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local ChatTag = {}

function ChatTag.start()
	TextChatService.OnIncomingMessage = function(message: TextChatMessage): TextChatMessageProperties?
		local source = message.TextSource
		local player = if source then Players:GetPlayerByUserId(source.UserId) else nil
		if not player or not player:GetAttribute("VIP") then
			return nil
		end
		local properties = Instance.new("TextChatMessageProperties")
		properties.PrefixText = `<font color="#FFCD3C"><b>[VIP]</b> {message.PrefixText}</font>`
		return properties
	end
end

return ChatTag
