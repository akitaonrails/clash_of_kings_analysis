----------------------------
-- Author: Elex
-- Date: 2026-03-18 Wednesday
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
local PaoKuMainLevelCell_ui = class("PaoKuMainLevelCell_ui")

--#ui propertys


--#function
function PaoKuMainLevelCell_ui:create(owner, viewType, paramTable)
	local ret = PaoKuMainLevelCell_ui.new()
	CustomUtility:LoadUi("PaoKuMainLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuMainLevelCell_ui:initLang()
end

function PaoKuMainLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuMainLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PaoKuMainLevelCell_ui

