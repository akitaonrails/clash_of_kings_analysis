----------------------------
-- Author: Elex
-- Date: 2021-03-30 Tuesday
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
local DiamondFlopMainView_ui = class("DiamondFlopMainView_ui")

--#ui propertys


--#function
function DiamondFlopMainView_ui:create(owner, viewType, paramTable)
	local ret = DiamondFlopMainView_ui.new()
	CustomUtility:LoadUi("DiamondFlopMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DiamondFlopMainView_ui:initLang()
	ButtonSmoker:setText(self.m_btnIdentify, "52132120")
	MarqueeSmoker:setText(self.m_lb2, "52132119")
	MarqueeSmoker:setText(self.m_lb1, "52132114")
end

function DiamondFlopMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondFlopMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DiamondFlopMainView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DiamondFlopMainView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function DiamondFlopMainView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function DiamondFlopMainView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function DiamondFlopMainView_ui:onClickBtnIdentify(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnIdentify", pSender, event)
end

function DiamondFlopMainView_ui:onClickDiamond(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDiamond", pSender, event)
end

function DiamondFlopMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_TVCards", "game.activity.DiamondFlop.DiamondFlopCardsCell", 0, 3, "DiamondFlopCardsCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 2, "FestivalActivitiesRewardCell")
end

function DiamondFlopMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DiamondFlopMainView_ui

