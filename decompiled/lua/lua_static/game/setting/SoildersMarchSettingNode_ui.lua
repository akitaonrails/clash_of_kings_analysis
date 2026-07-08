----------------------------
-- Author: Elex
-- Date: 2022-09-06 Tuesday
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
local SoildersMarchSettingNode_ui = class("SoildersMarchSettingNode_ui")

--#ui propertys


--#function
function SoildersMarchSettingNode_ui:create(owner, viewType, paramTable)
	local ret = SoildersMarchSettingNode_ui.new()
	CustomUtility:DoRes(504, true)
	CustomUtility:LoadUi("SoildersMarchSettingNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoildersMarchSettingNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "108634")
	ButtonSmoker:setText(self.m_btn2, "108635")
	ButtonSmoker:setText(self.m_btn3, "108636")
end

function SoildersMarchSettingNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoildersMarchSettingNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoildersMarchSettingNode_ui:onClickBtn14Army(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn14Army", pSender, event)
end

function SoildersMarchSettingNode_ui:onClickLvOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLvOrder", pSender, event)
end

function SoildersMarchSettingNode_ui:onClickTypeOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTypeOrder", pSender, event)
end

function SoildersMarchSettingNode_ui:onClickNumOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumOrder", pSender, event)
end

function SoildersMarchSettingNode_ui:onFormationExternClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormationExternClick", pSender, event)
end

function SoildersMarchSettingNode_ui:onFormation6Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation6Click", pSender, event)
end

function SoildersMarchSettingNode_ui:onFormation7Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation7Click", pSender, event)
end

function SoildersMarchSettingNode_ui:onFormation8Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation8Click", pSender, event)
end

function SoildersMarchSettingNode_ui:onFormation9Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation9Click", pSender, event)
end

function SoildersMarchSettingNode_ui:onFormation10Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFormation10Click", pSender, event)
end

return SoildersMarchSettingNode_ui

