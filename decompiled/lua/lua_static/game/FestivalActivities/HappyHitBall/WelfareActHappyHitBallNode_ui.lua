----------------------------
-- Author: Elex
-- Date: 2024-10-17 Thursday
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
local WelfareActHappyHitBallNode_ui = class("WelfareActHappyHitBallNode_ui")

--#ui propertys


--#function
function WelfareActHappyHitBallNode_ui:create(owner, viewType, paramTable)
	local ret = WelfareActHappyHitBallNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WelfareActHappyHitBallNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WelfareActHappyHitBallNode_ui:initLang()
	LabelSmoker:setText(self.m_plblTarget, "682084")
	LabelSmoker:setText(self.m_plblRwd, "682184")
end

function WelfareActHappyHitBallNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareActHappyHitBallNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WelfareActHappyHitBallNode_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function WelfareActHappyHitBallNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function WelfareActHappyHitBallNode_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function WelfareActHappyHitBallNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.FestivalActivities.HappyHitBall.WelfareActHappyHitBallCell", 1, 10, "WelfareActHappyHitBallCell")
end

function WelfareActHappyHitBallNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WelfareActHappyHitBallNode_ui

