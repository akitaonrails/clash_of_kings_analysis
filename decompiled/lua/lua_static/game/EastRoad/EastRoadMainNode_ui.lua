----------------------------
-- Author: Elex
-- Date: 2022-05-24 Tuesday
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
local EastRoadMainNode_ui = class("EastRoadMainNode_ui")

--#ui propertys


--#function
function EastRoadMainNode_ui:create(owner, viewType, paramTable)
	local ret = EastRoadMainNode_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("EastRoadMainNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EastRoadMainNode_ui:initLang()
	LabelSmoker:setText(self.m_text5, "52045261")
	ButtonSmoker:setText(self.m_btn, "115801")
end

function EastRoadMainNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EastRoadMainNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EastRoadMainNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return EastRoadMainNode_ui

