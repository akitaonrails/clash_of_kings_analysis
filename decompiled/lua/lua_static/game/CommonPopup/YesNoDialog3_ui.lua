----------------------------
-- Author: Elex
-- Date: 2024-05-08 Wednesday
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
local YesNoDialog3_ui = class("YesNoDialog3_ui")

--#ui propertys


--#function
function YesNoDialog3_ui:create(owner, viewType, paramTable)
	local ret = YesNoDialog3_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("YesNoDialog3.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function YesNoDialog3_ui:initLang()
	ButtonSmoker:setText(self.m_btnCancel, "cancel_btn_label")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function YesNoDialog3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function YesNoDialog3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function YesNoDialog3_ui:onClickBtnCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCancel", pSender, event)
end

function YesNoDialog3_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return YesNoDialog3_ui

