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
local PVEMiniMapUpNode_ui = class("PVEMiniMapUpNode_ui")

--#ui propertys


--#function
function PVEMiniMapUpNode_ui:create(owner, viewType, paramTable)
	local ret = PVEMiniMapUpNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVEMiniMapUpNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEMiniMapUpNode_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52630580")
	LabelSmoker:setText(self.m_lblFogExplore, "151640")
end

function PVEMiniMapUpNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEMiniMapUpNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEMiniMapUpNode_ui:onClickIntro(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIntro", pSender, event)
end

function PVEMiniMapUpNode_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function PVEMiniMapUpNode_ui:onBtnClickMiniMap(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClickMiniMap", pSender, event)
end

return PVEMiniMapUpNode_ui

