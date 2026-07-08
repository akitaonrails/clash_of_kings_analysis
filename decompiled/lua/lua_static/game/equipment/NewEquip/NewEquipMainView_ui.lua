----------------------------
-- Author: Elex
-- Date: 2022-02-25 Friday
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
local NewEquipMainView_ui = class("NewEquipMainView_ui")

--#ui propertys


--#function
function NewEquipMainView_ui:create(owner, viewType, paramTable)
	local ret = NewEquipMainView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(308, true)
	CustomUtility:DoRes(503, true)
	CustomUtility:LoadUi("NewEquipMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewEquipMainView_ui:initLang()
	LabelSmoker:setText(self.m_smeltLabel, "10200312")
	LabelSmoker:setText(self.m_stoneLabel, "190217")
end

function NewEquipMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewEquipMainView_ui:onClickSite0Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite0Btn", pSender, event)
end

function NewEquipMainView_ui:onClickSite1Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite1Btn", pSender, event)
end

function NewEquipMainView_ui:onClickSite2Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite2Btn", pSender, event)
end

function NewEquipMainView_ui:onClickSite3Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite3Btn", pSender, event)
end

function NewEquipMainView_ui:onClickSite4Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite4Btn", pSender, event)
end

function NewEquipMainView_ui:onClickSite5Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite5Btn", pSender, event)
end

function NewEquipMainView_ui:onClickSite6Btn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSite6Btn", pSender, event)
end

function NewEquipMainView_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function NewEquipMainView_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

return NewEquipMainView_ui

