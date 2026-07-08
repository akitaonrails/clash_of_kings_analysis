----------------------------
-- Author: Elex
-- Date: 2025-05-15 Thursday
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
local HLSoildersMarchSettingNode_ui = class("HLSoildersMarchSettingNode_ui")

--#ui propertys


--#function
function HLSoildersMarchSettingNode_ui:create(owner, viewType, paramTable)
	local ret = HLSoildersMarchSettingNode_ui.new()
	CustomUtility:DoRes(504, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HLSoildersMarchSettingNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HLSoildersMarchSettingNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "108634")
	ButtonSmoker:setText(self.m_btn2, "108635")
	ButtonSmoker:setText(self.m_btn3, "108636")
end

function HLSoildersMarchSettingNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HLSoildersMarchSettingNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HLSoildersMarchSettingNode_ui:onClickBtn14Army(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn14Army", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onClickLvOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLvOrder", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onClickTypeOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTypeOrder", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onClickNumOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumOrder", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onFormationExternClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationExternClick", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onFormation6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation6Click", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onFormation7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation7Click", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onFormation8Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation8Click", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onFormation9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation9Click", pSender, event)
end

function HLSoildersMarchSettingNode_ui:onFormation10Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation10Click", pSender, event)
end

return HLSoildersMarchSettingNode_ui

