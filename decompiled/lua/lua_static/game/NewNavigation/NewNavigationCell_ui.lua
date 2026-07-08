----------------------------
-- Author: Elex
-- Date: 2025-09-24 Wednesday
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
local NewNavigationCell_ui = class("NewNavigationCell_ui")

--#ui propertys


--#function
function NewNavigationCell_ui:create(owner, viewType, paramTable)
	local ret = NewNavigationCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewNavigationCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewNavigationCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF32, "52792198")
	ButtonSmoker:setText(self.m_btnUp, "151435")
	ButtonSmoker:setText(self.m_btnRecall, "550039")
end

function NewNavigationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewNavigationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewNavigationCell_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function NewNavigationCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function NewNavigationCell_ui:onClickSpeed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpeed", pSender, event)
end

function NewNavigationCell_ui:onClickRecall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecall", pSender, event)
end

return NewNavigationCell_ui

