----------------------------
-- Author: Elex
-- Date: 2026-03-17 Tuesday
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
local PaoKuSoldierPos_ui = class("PaoKuSoldierPos_ui")

--#ui propertys


--#function
function PaoKuSoldierPos_ui:create(owner, viewType, paramTable)
	local ret = PaoKuSoldierPos_ui.new()
	CustomUtility:LoadUi("PaoKuSoldierPos.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuSoldierPos_ui:initLang()
end

function PaoKuSoldierPos_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuSoldierPos_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PaoKuSoldierPos_ui

