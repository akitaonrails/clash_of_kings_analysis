----------------------------
-- Author: Elex
-- Date: 2023-11-13 Monday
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
local DragonWarCellConfirmView_ui = class("DragonWarCellConfirmView_ui")

--#ui propertys


--#function
function DragonWarCellConfirmView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarCellConfirmView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWarCellConfirmView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarCellConfirmView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle2, "52525604")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function DragonWarCellConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarCellConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarCellConfirmView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonWarCellConfirmView_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

return DragonWarCellConfirmView_ui

