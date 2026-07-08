----------------------------
-- Author: Elex
-- Date: 2025-10-13 Monday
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
local YesNoDialog5_ui = class("YesNoDialog5_ui")

--#ui propertys


--#function
function YesNoDialog5_ui:create(owner, viewType, paramTable)
	local ret = YesNoDialog5_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("YesNoDialog5.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function YesNoDialog5_ui:initLang()
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function YesNoDialog5_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function YesNoDialog5_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function YesNoDialog5_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function YesNoDialog5_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return YesNoDialog5_ui

