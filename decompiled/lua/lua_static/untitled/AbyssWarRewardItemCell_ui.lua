----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarRewardItemCell_ui = class("AbyssWarRewardItemCell_ui")

--#ui propertys


--#function
function AbyssWarRewardItemCell_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarRewardItemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AbyssWarRewardItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarRewardItemCell_ui:initLang()
end

function AbyssWarRewardItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarRewardItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AbyssWarRewardItemCell_ui

