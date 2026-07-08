----------------------------
-- Author: Elex
-- Date: 2018-10-12 Friday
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
local FestivalActivitiesHeroNode_ui = class("FestivalActivitiesHeroNode_ui")

--#ui propertys


--#function
function FestivalActivitiesHeroNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesHeroNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesHeroNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesHeroNode_ui:initLang()
end

function FestivalActivitiesHeroNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesHeroNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesHeroNode_ui:onClickRecruit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecruit", pSender, event)
end

function FestivalActivitiesHeroNode_ui:onClickExtraDebris(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExtraDebris", pSender, event)
end

return FestivalActivitiesHeroNode_ui

