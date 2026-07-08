----------------------------
-- Author: Elex
-- Date: 2021-05-17 Monday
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
local TroopsTranningMainNode_ui = class("TroopsTranningMainNode_ui")

--#ui propertys


--#function
function TroopsTranningMainNode_ui:create(owner, viewType, paramTable)
	local ret = TroopsTranningMainNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("TroopsTranningMainNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TroopsTranningMainNode_ui:initLang()
	LabelSmoker:setText(self.m_text5, "138034")
	LabelSmoker:setText(self.m_text6, "138008")
	ButtonSmoker:setText(self.m_btn1, "165220")
end

function TroopsTranningMainNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TroopsTranningMainNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TroopsTranningMainNode_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function TroopsTranningMainNode_ui:onClickNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo", pSender, event)
end

function TroopsTranningMainNode_ui:onClickNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo", pSender, event)
end

function TroopsTranningMainNode_ui:onClickNo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNo", pSender, event)
end

function TroopsTranningMainNode_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

return TroopsTranningMainNode_ui

