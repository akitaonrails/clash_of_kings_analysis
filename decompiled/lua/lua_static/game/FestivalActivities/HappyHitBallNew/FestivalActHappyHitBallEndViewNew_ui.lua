----------------------------
-- Author: Elex
-- Date: 2024-04-08 Monday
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
local FestivalActHappyHitBallEndViewNew_ui = class("FestivalActHappyHitBallEndViewNew_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallEndViewNew_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallEndViewNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActHappyHitBallEndViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActHappyHitBallEndViewNew_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle1, "52044958")
	LabelSmoker:setText(self.m_lbTitle2, "682184")
	LabelSmoker:setText(self.m_lbTitle3, "101274")
end

function FestivalActHappyHitBallEndViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallEndViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHappyHitBallEndViewNew_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FestivalActHappyHitBallEndViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallEndCell", 1, 10, "FestivalActHappyHitBallEndCell")
end

function FestivalActHappyHitBallEndViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActHappyHitBallEndViewNew_ui

