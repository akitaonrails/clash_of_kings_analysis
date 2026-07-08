----------------------------
-- Author: Elex
-- Date: 2020-12-04 Friday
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
local FestivalActHappyHitBallView_ui = class("FestivalActHappyHitBallView_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallView_ui.new()
	CustomUtility:LoadUi("FestivalActHappyHitBallView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHappyHitBallView_ui:initLang()
end

function FestivalActHappyHitBallView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHappyHitBallView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FestivalActHappyHitBallView_ui

