----------------------------
-- Author: Elex
-- Date: 2026-06-03 Wednesday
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
local GreenMileStoneCell_ui = class("GreenMileStoneCell_ui")

--#ui propertys


--#function
function GreenMileStoneCell_ui:create(owner, viewType, paramTable)
	local ret = GreenMileStoneCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GreenMileStoneCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GreenMileStoneCell_ui:initLang()
end

function GreenMileStoneCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GreenMileStoneCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GreenMileStoneCell_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

return GreenMileStoneCell_ui

