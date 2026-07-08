----------------------------
-- Author: Elex
-- Date: 2019-06-14 Friday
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
local DragonWarmTimeRwdView_ui = class("DragonWarmTimeRwdView_ui")

--#ui propertys


--#function
function DragonWarmTimeRwdView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmTimeRwdView_ui.new()
	CustomUtility:LoadUi("DragonWarmTimeRwdView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmTimeRwdView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF12, "105036")
	LabelSmoker:setText(self.m_titleTTF, "9711039")
	LabelSmoker:setText(self.m_msgLabel, "9711079")
end

function DragonWarmTimeRwdView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmTimeRwdView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarmTimeRwdView_ui:onClickGetRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetRwd", pSender, event)
end

function DragonWarmTimeRwdView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return DragonWarmTimeRwdView_ui

