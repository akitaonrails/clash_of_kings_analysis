----------------------------
-- Author: Elex
-- Date: 2020-02-28 Friday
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
local CivilizationCelebrationBuffNode_ui = class("CivilizationCelebrationBuffNode_ui")

--#ui propertys


--#function
function CivilizationCelebrationBuffNode_ui:create(owner, viewType, paramTable)
	local ret = CivilizationCelebrationBuffNode_ui.new()
	CustomUtility:LoadUi("CivilizationCelebrationBuffNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationCelebrationBuffNode_ui:initLang()
	LabelSmoker:setText(self.m_lblBuffTips, "623054")
	LabelSmoker:setText(self.m_lblBuffTipsTemp, "623054")
	LabelSmoker:setText(self.m_lblBuff1, "138082")
	LabelSmoker:setText(self.m_lblBuff2, "138082")
	LabelSmoker:setText(self.m_lblBuff3, "138082")
	ButtonSmoker:setText(self.m_btnGo, "623055")
end

function CivilizationCelebrationBuffNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCelebrationBuffNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationCelebrationBuffNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function CivilizationCelebrationBuffNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.Carnival.CivilizationCelebrationBuffCell", 1, 3, "CivilizationCelebrationBuffCell")
end

function CivilizationCelebrationBuffNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationCelebrationBuffNode_ui

