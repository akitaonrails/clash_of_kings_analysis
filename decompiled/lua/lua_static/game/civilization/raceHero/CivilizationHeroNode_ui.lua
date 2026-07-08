----------------------------
-- Author: Elex
-- Date: 2020-11-25 Wednesday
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
local CivilizationHeroNode_ui = class("CivilizationHeroNode_ui")

--#ui propertys


--#function
function CivilizationHeroNode_ui:create(owner, viewType, paramTable)
	local ret = CivilizationHeroNode_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("CivilizationHeroNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationHeroNode_ui:initLang()
	LabelSmoker:setText(self.m_hintText, "5530308")
end

function CivilizationHeroNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationHeroNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationHeroNode_ui:onClickHero(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHero", pSender, event)
end

function CivilizationHeroNode_ui:onClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill", pSender, event)
end

function CivilizationHeroNode_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

return CivilizationHeroNode_ui

