----------------------------
-- Author: Elex
-- Date: 2019-03-25 Monday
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
local KingdomWarDiceChessboardLayer_ui = class("KingdomWarDiceChessboardLayer_ui")

--#ui propertys


--#function
function KingdomWarDiceChessboardLayer_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDiceChessboardLayer_ui.new()
	CustomUtility:LoadUi("KingdomWarDiceChessboardLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomWarDiceChessboardLayer_ui:initLang()
end

function KingdomWarDiceChessboardLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDiceChessboardLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomWarDiceChessboardLayer_ui

