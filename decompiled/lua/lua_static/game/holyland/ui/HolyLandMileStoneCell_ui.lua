----------------------------
-- Author: Elex
-- Date: 2025-09-29 Monday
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
local HolyLandMileStoneCell_ui = class("HolyLandMileStoneCell_ui")

--#ui propertys


--#function
function HolyLandMileStoneCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandMileStoneCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("HolyLandMileStoneCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandMileStoneCell_ui:initLang()
end

function HolyLandMileStoneCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandMileStoneCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandMileStoneCell_ui:onGetRewardClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClicked", pSender, event)
end

return HolyLandMileStoneCell_ui

