----------------------------
-- Author: Elex
-- Date: 2024-09-02 Monday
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
local OwnerFilterNode_ui = class("OwnerFilterNode_ui")

--#ui propertys


--#function
function OwnerFilterNode_ui:create(owner, viewType, paramTable)
	local ret = OwnerFilterNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OwnerFilterNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OwnerFilterNode_ui:initLang()
	LabelSmoker:setText(self.m_labelGemAll, "102145")
	ButtonSmoker:setText(self.m_btnGemOk, "101274")
end

function OwnerFilterNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OwnerFilterNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OwnerFilterNode_ui:onClickBg(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBg", pSender, event)
end

function OwnerFilterNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function OwnerFilterNode_ui:onClickAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAll", pSender, event)
end

function OwnerFilterNode_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return OwnerFilterNode_ui

