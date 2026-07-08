----------------------------
-- Author: Elex
-- Date: 2021-06-07 Monday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local GameChessPiece_ui = class("GameChessPiece_ui")

--#ui propertys


--#function
function GameChessPiece_ui:create(owner, viewType, paramTable)
	local ret = GameChessPiece_ui.new()
	CustomUtility:LoadUi("GameChessPiece.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GameChessPiece_ui:initLang()
end

function GameChessPiece_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GameChessPiece_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GameChessPiece_ui

