----------------------------
-- Author: Elex
-- Date: 2018-06-15 Friday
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
local DragonCave_New_ui = class("DragonCave_New_ui")

--#ui propertys


--#function
function DragonCave_New_ui:create(owner, viewType)
	local ret = DragonCave_New_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("DragonCave_New.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonCave_New_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
	LabelSmoker:setText(self.m_skillTxt, "164820")
	LabelSmoker:setText(self.m_intimacyTxt, "164325")
end

function DragonCave_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonCave_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonCave_New_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function DragonCave_New_ui:onListShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onListShare", pSender, event)
end

function DragonCave_New_ui:OnClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClickSkill", pSender, event)
end

function DragonCave_New_ui:onClickIntimacy(pSender, event)
	ButtonSmoker:openUiInScreen(self, "", pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIntimacy", pSender, event)
end

function DragonCave_New_ui:OnClicktalent(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClicktalent", pSender, event)
end

function DragonCave_New_ui:OnClickSpeed(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClickSpeed", pSender, event)
end

function DragonCave_New_ui:onUpLevelButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpLevelButtonClick", pSender, event)
end

function DragonCave_New_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

return DragonCave_New_ui

