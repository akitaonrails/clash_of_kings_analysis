----------------------------
-- Author: Elex
-- Date: 2023-10-23 Monday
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
local PVEGameUINode_ui = class("PVEGameUINode_ui")

--#ui propertys


--#function
function PVEGameUINode_ui:create(owner, viewType, paramTable)
	local ret = PVEGameUINode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEGameUINode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEGameUINode_ui:initLang()
	LabelSmoker:setText(self.m_lblFogExplore, "151640")
	LabelSmoker:setText(self.m_pvelb1, "52630003")
	LabelSmoker:setText(self.m_pvelb2, "52630004")
	LabelSmoker:setText(self.m_pvelb3, "52630005")
	LabelSmoker:setText(self.m_pvelb4, "52630006")
end

function PVEGameUINode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEGameUINode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEGameUINode_ui:onclickbtn22(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclickbtn22", pSender, event)
end

function PVEGameUINode_ui:onBtnClickRole(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickRole", pSender, event)
end

function PVEGameUINode_ui:onBtnClickMiniMap(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickMiniMap", pSender, event)
end

function PVEGameUINode_ui:onclickbtn11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onclickbtn11", pSender, event)
end

function PVEGameUINode_ui:onBtnClickRole(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickRole", pSender, event)
end

function PVEGameUINode_ui:onBtnClickEquip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickEquip", pSender, event)
end

function PVEGameUINode_ui:onBtnClickBag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickBag", pSender, event)
end

function PVEGameUINode_ui:onBtnClickAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickAlliance", pSender, event)
end

function PVEGameUINode_ui:onBtnClickLog(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickLog", pSender, event)
end

function PVEGameUINode_ui:onBtnClickChat(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickChat", pSender, event)
end

function PVEGameUINode_ui:onBtnClickTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickTask", pSender, event)
end

function PVEGameUINode_ui:onBtnClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickSearch", pSender, event)
end

return PVEGameUINode_ui

