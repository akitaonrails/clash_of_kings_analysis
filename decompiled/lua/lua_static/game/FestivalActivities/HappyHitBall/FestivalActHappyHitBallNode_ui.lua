----------------------------
-- Author: Elex
-- Date: 2021-01-29 Friday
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
local FestivalActHappyHitBallNode_ui = class("FestivalActHappyHitBallNode_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallNode_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActHappyHitBallNode_ui:initLang()
end

function FestivalActHappyHitBallNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHappyHitBallNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActHappyHitBallNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActHappyHitBallNode_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function FestivalActHappyHitBallNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallCell", 1, 10, "FestivalActHappyHitBallCell")
end

function FestivalActHappyHitBallNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActHappyHitBallNode_ui

