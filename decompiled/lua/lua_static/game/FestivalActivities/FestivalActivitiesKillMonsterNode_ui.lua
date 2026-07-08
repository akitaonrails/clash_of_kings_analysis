----------------------------
-- Author: Elex
-- Date: 2019-02-15 Friday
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
local FestivalActivitiesKillMonsterNode_ui = class("FestivalActivitiesKillMonsterNode_ui")

--#ui propertys


--#function
function FestivalActivitiesKillMonsterNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesKillMonsterNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesKillMonsterNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesKillMonsterNode_ui:initLang()
	ButtonSmoker:setText(self.m_gotoBtn, "4249717")
end

function FestivalActivitiesKillMonsterNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesKillMonsterNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesKillMonsterNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

return FestivalActivitiesKillMonsterNode_ui

