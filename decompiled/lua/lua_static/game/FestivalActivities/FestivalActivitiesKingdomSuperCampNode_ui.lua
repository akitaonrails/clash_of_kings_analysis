----------------------------
-- Author: Elex
-- Date: 2019-07-11 Thursday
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
local FestivalActivitiesKingdomSuperCampNode_ui = class("FestivalActivitiesKingdomSuperCampNode_ui")

--#ui propertys


--#function
function FestivalActivitiesKingdomSuperCampNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesKingdomSuperCampNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesKingdomSuperCampNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesKingdomSuperCampNode_ui:initLang()
	LabelSmoker:setText(self.m_shareTimeLabel, "301149")
	ButtonSmoker:setText(self.m_gotoBtn, "4249717")
end

function FestivalActivitiesKingdomSuperCampNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesKingdomSuperCampNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesKingdomSuperCampNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FestivalActivitiesKingdomSuperCampNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesKingdomSuperCampNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActivitiesKingdomSuperCampNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesKingdomSuperCampNode_ui

