----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local SBFEServerNode_ui = class("SBFEServerNode_ui")

--#ui propertys


--#function
function SBFEServerNode_ui:create(owner, viewType, paramTable)
	local ret = SBFEServerNode_ui.new()
	CustomUtility:LoadUi("SBFEServerNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEServerNode_ui:initLang()
	ButtonSmoker:setText(self.m_serverBtn, "41576312")
	ButtonSmoker:setText(self.m_allianceBtn, "41576313")
	ButtonSmoker:setText(self.m_playerBtn, "41576314")
end

function SBFEServerNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEServerNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEServerNode_ui:onClickServer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickServer", pSender, event)
end

function SBFEServerNode_ui:onClickAlliance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAlliance", pSender, event)
end

function SBFEServerNode_ui:onClickPlayer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayer", pSender, event)
end

return SBFEServerNode_ui

