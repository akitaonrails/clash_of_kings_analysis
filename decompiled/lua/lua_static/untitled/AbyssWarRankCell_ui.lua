----------------------------
-- Author: Elex
-- Date: 2025-11-19 Wednesday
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
local AbyssWarRankCell_ui = class("AbyssWarRankCell_ui")

--#ui propertys


--#function
function AbyssWarRankCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarRankCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AbyssWarRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarRankCell_ui:initLang()
end

function AbyssWarRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarRankCell_ui

