----------------------------
-- Author: Elex
-- Date: 2026-06-15 Monday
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
local StrongestLordBonusPointCell_ui = class("StrongestLordBonusPointCell_ui")

--#ui propertys


--#function
function StrongestLordBonusPointCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordBonusPointCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StrongestLordBonusPointCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordBonusPointCell_ui:initLang()
	LabelSmoker:setText(self.m_lbBtn, "9440881")
end

function StrongestLordBonusPointCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordBonusPointCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordBonusPointCell_ui:onBtnRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRewardClick", pSender, event)
end

function StrongestLordBonusPointCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function StrongestLordBonusPointCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordBonusPointCell_ui

