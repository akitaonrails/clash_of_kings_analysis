----------------------------
-- Author: Elex
-- Date: 2025-10-13 Monday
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
local FestivalActRewardTip_ui = class("FestivalActRewardTip_ui")

--#ui propertys


--#function
function FestivalActRewardTip_ui:create(owner, viewType, paramTable)
	local ret = FestivalActRewardTip_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalActRewardTip.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActRewardTip_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTittleName, "561017")
end

function FestivalActRewardTip_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActRewardTip_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActRewardTip_ui:onButtonClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClose", pSender, event)
end

function FestivalActRewardTip_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function FestivalActRewardTip_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActRewardTip_ui

