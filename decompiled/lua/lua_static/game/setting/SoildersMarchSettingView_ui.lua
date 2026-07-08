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
local SoildersMarchSettingView_ui = class("SoildersMarchSettingView_ui")

--#ui propertys


--#function
function SoildersMarchSettingView_ui:create(owner, viewType, paramTable)
	local ret = SoildersMarchSettingView_ui.new()
	CustomUtility:LoadUi("SoildersMarchSettingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoildersMarchSettingView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "9711560")
	LabelSmoker:setText(self.m_pLabelTTF26, "9711561")
	LabelSmoker:setText(self.m_pLabelTTF25, "9711562")
	LabelSmoker:setText(self.m_pLabelTTF31, "9711565")
	LabelSmoker:setText(self.m_pLabelTTF30, "9711564")
	LabelSmoker:setText(self.m_pLabelTTF29, "9711563")
	ButtonSmoker:setText(self.m_saveBtn, "9711566")
end

function SoildersMarchSettingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoildersMarchSettingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoildersMarchSettingView_ui:onClickSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSave", pSender, event)
end

function SoildersMarchSettingView_ui:onClickNumOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumOrder", pSender, event)
end

function SoildersMarchSettingView_ui:onClickTypeOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTypeOrder", pSender, event)
end

function SoildersMarchSettingView_ui:onClickLvOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLvOrder", pSender, event)
end

return SoildersMarchSettingView_ui

