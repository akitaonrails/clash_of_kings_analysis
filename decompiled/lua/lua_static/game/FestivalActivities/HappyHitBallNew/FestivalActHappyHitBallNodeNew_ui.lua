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
local FestivalActHappyHitBallNodeNew_ui = class("FestivalActHappyHitBallNodeNew_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallNodeNew_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallNodeNew_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallNodeNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActHappyHitBallNodeNew_ui:initLang()
end

function FestivalActHappyHitBallNodeNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallNodeNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHappyHitBallNodeNew_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActHappyHitBallNodeNew_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActHappyHitBallNodeNew_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function FestivalActHappyHitBallNodeNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.FestivalActivities.HappyHitBall.FestivalActHappyHitBallCell", 1, 10, "FestivalActHappyHitBallCell")
end

function FestivalActHappyHitBallNodeNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActHappyHitBallNodeNew_ui

