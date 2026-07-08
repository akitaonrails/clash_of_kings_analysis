----------------------------
-- Author: Elex
-- Date: 2023-08-24 Thursday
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
local GuideGrowAction_ui = class("GuideGrowAction_ui")

--#ui propertys


--#function
function GuideGrowAction_ui:create(owner, viewType, paramTable)
	local ret = GuideGrowAction_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("GuideGrowAction.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GuideGrowAction_ui:initLang()
	LabelSmoker:setText(self.m_lbUnlock1, "l;aks;dlk")
	LabelSmoker:setText(self.m_lbUnlock2, "l;aks;dlk")
	LabelSmoker:setText(self.m_lbDesc, "52381391")
	ButtonSmoker:setText(self.m_btnGo, "9461549")
end

function GuideGrowAction_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GuideGrowAction_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GuideGrowAction_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function GuideGrowAction_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbReward", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 3, "FestivalActivitiesRewardCell")
end

function GuideGrowAction_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GuideGrowAction_ui

