----------------------------
-- Author: Elex
-- Date: 2025-11-04 Tuesday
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
local HolyLandWarSituationCell_ui = class("HolyLandWarSituationCell_ui")

--#ui propertys


--#function
function HolyLandWarSituationCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandWarSituationCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandWarSituationCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandWarSituationCell_ui:initLang()
end

function HolyLandWarSituationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandWarSituationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandWarSituationCell_ui:onAttackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackClick", pSender, event)
end

function HolyLandWarSituationCell_ui:onSupportClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSupportClick", pSender, event)
end

function HolyLandWarSituationCell_ui:onLookOverClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLookOverClick", pSender, event)
end

function HolyLandWarSituationCell_ui:onAssemblleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAssemblleClick", pSender, event)
end

function HolyLandWarSituationCell_ui:onClickGoTo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoTo", pSender, event)
end

return HolyLandWarSituationCell_ui

