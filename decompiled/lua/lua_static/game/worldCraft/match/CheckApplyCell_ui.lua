----------------------------
-- Author: Elex
-- Date: 2020-07-14 Tuesday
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
local CheckApplyCell_ui = class("CheckApplyCell_ui")

--#ui propertys


--#function
function CheckApplyCell_ui:create(owner, viewType, paramTable)
	local ret = CheckApplyCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("WorldCraftCheckApplyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CheckApplyCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF6, "45000343")
	LabelSmoker:setText(self.m_pLabelTTF8, "45000342")
end

function CheckApplyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CheckApplyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CheckApplyCell_ui:onClickRefuse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefuse", pSender, event)
end

function CheckApplyCell_ui:onClickAgree(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAgree", pSender, event)
end

return CheckApplyCell_ui

