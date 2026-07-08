----------------------------
-- Author: Elex
-- Date: 2022-03-29 Tuesday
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
local BallGameMainView_ui = class("BallGameMainView_ui")

--#ui propertys


--#function
function BallGameMainView_ui:create(owner, viewType, paramTable)
	local ret = BallGameMainView_ui.new()
	CustomUtility:LoadUi("BallGameMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BallGameMainView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52396230")
	LabelSmoker:setText(self.m_lb2, "52396231")
	LabelSmoker:setText(self.m_lbFinish, "52391234")
	ButtonSmoker:setText(self.m_btnStart, "52045201")
end

function BallGameMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BallGameMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BallGameMainView_ui:onClickBtnStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnStart", pSender, event)
end

function BallGameMainView_ui:onClickHideBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHideBtn", pSender, event)
end

function BallGameMainView_ui:onClickBtnDebug(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDebug", pSender, event)
end

function BallGameMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function BallGameMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BallGameMainView_ui

