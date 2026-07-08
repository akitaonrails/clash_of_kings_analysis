----------------------------
-- Author: Elex
-- Date: 2023-07-26 Wednesday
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
local FestivalActHappyHitBallEndView_ui = class("FestivalActHappyHitBallEndView_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallEndView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallEndView_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallEndView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActHappyHitBallEndView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle1, "52044958")
	LabelSmoker:setText(self.m_lbTitle2, "682184")
	LabelSmoker:setText(self.m_lbTitle3, "101274")
end

function FestivalActHappyHitBallEndView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallEndView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHappyHitBallEndView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FestivalActHappyHitBallEndView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallEndCell", 1, 10, "FestivalActHappyHitBallEndCell")
end

function FestivalActHappyHitBallEndView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActHappyHitBallEndView_ui

