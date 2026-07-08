----------------------------
-- Author: Elex
-- Date: 2022-03-09 Wednesday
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
local BallGameResultView_ui = class("BallGameResultView_ui")

--#ui propertys


--#function
function BallGameResultView_ui:create(owner, viewType, paramTable)
	local ret = BallGameResultView_ui.new()
	CustomUtility:LoadUi("BallGameResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BallGameResultView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52396230")
	ButtonSmoker:setText(self.m_btn1, "682655")
	ButtonSmoker:setText(self.m_btn2, "101274")
end

function BallGameResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BallGameResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BallGameResultView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function BallGameResultView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function BallGameResultView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function BallGameResultView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BallGameResultView_ui

