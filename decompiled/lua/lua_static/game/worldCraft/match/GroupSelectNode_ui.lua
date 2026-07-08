----------------------------
-- Author: Elex
-- Date: 2020-08-11 Tuesday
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
local GroupSelectNode_ui = class("GroupSelectNode_ui")

--#ui propertys


--#function
function GroupSelectNode_ui:create(owner, viewType, paramTable)
	local ret = GroupSelectNode_ui.new()
	CustomUtility:LoadUi("WorldCraftGroupSelectNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GroupSelectNode_ui:initLang()
	LabelSmoker:setText(self.m_titleText, "45000283")
	ButtonSmoker:setText(self.m_applyBtn1, "45000289")
	ButtonSmoker:setText(self.m_applyBtn2, "45000289")
	ButtonSmoker:setText(self.m_applyBtn3, "45000289")
	ButtonSmoker:setText(self.m_applyBtn4, "45000289")
end

function GroupSelectNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GroupSelectNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GroupSelectNode_ui:onClickApply1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply1", pSender, event)
end

function GroupSelectNode_ui:onClickApply2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply2", pSender, event)
end

function GroupSelectNode_ui:onClickApply3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply3", pSender, event)
end

function GroupSelectNode_ui:onClickApply4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply4", pSender, event)
end

function GroupSelectNode_ui:onClickRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwd", pSender, event)
end

return GroupSelectNode_ui

