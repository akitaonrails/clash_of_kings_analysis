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
local WelfareActHappyHitBallNodeNew_ui = class("WelfareActHappyHitBallNodeNew_ui")

--#ui propertys


--#function
function WelfareActHappyHitBallNodeNew_ui:create(owner, viewType, paramTable)
	local ret = WelfareActHappyHitBallNodeNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WelfareActHappyHitBallNodeNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WelfareActHappyHitBallNodeNew_ui:initLang()
	LabelSmoker:setText(self.m_plblTarget, "682084")
	LabelSmoker:setText(self.m_plblRwd, "682184")
end

function WelfareActHappyHitBallNodeNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareActHappyHitBallNodeNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WelfareActHappyHitBallNodeNew_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function WelfareActHappyHitBallNodeNew_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function WelfareActHappyHitBallNodeNew_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function WelfareActHappyHitBallNodeNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.FestivalActivities.HappyHitBallNew.WelfareActHappyHitBallCellNew", 1, 10, "WelfareActHappyHitBallCellNew")
end

function WelfareActHappyHitBallNodeNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WelfareActHappyHitBallNodeNew_ui

