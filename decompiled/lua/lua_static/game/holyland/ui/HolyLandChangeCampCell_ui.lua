----------------------------
-- Author: Elex
-- Date: 2025-05-14 Wednesday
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
local HolyLandChangeCampCell_ui = class("HolyLandChangeCampCell_ui")

--#ui propertys


--#function
function HolyLandChangeCampCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandChangeCampCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandChangeCampCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandChangeCampCell_ui:initLang()
end

function HolyLandChangeCampCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandChangeCampCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandChangeCampCell_ui:onApplyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onApplyClick", pSender, event)
end

function HolyLandChangeCampCell_ui:onJoinClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJoinClick", pSender, event)
end

return HolyLandChangeCampCell_ui

