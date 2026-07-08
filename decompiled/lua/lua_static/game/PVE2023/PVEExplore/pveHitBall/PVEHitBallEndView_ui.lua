----------------------------
-- Author: Elex
-- Date: 2023-05-03 Wednesday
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
local PVEHitBallEndView_ui = class("PVEHitBallEndView_ui")

--#ui propertys


--#function
function PVEHitBallEndView_ui:create(owner, viewType, paramTable)
	local ret = PVEHitBallEndView_ui.new()
	CustomUtility:LoadUi("PVEHitBallEndView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVEHitBallEndView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle1, "52044958")
	LabelSmoker:setText(self.m_lbTitle2, "682184")
	LabelSmoker:setText(self.m_lbTitle3, "101274")
	LabelSmoker:setText(self.m_lbScore, "52044958")
end

function PVEHitBallEndView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEHitBallEndView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEHitBallEndView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function PVEHitBallEndView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallEndCell", 1, 10, "FestivalActHappyHitBallEndCell")
end

function PVEHitBallEndView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVEHitBallEndView_ui

