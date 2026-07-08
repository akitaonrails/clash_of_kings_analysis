----------------------------
-- Author: Elex
-- Date: 2020-09-04 Friday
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
local AgainistNode_ui = class("AgainistNode_ui")

--#ui propertys


--#function
function AgainistNode_ui:create(owner, viewType, paramTable)
	local ret = AgainistNode_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftAgainistNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AgainistNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF68, "45000291")
	LabelSmoker:setText(self.m_pLabelTTF69, "45000298")
	LabelSmoker:setText(self.m_pLabelTTF76, "52023010")
	LabelSmoker:setText(self.m_pLabelTTF82, "52023013")
	ButtonSmoker:setText(self.m_matchBtn, "52023011")
end

function AgainistNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AgainistNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AgainistNode_ui:onClickMatch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMatch", pSender, event)
end

return AgainistNode_ui

