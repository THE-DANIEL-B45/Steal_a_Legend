--!strict
-- Único script do cliente. As telas entram aqui na etapa 3.
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Remotes"))

Remotes.event("StateChanged")
print("[Cliente] iniciado")
