----------------------------
-- Author: Elex
-- Date: 2024-05-06 Monday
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
local FestivalActHappyHitBallViewNew_ui = class("FestivalActHappyHitBallViewNew_ui")

--#ui propertys


--#function
function FestivalActHappyHitBallViewNew_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHappyHitBallViewNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActHappyHitBallViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHappyHitBallViewNew_ui:initLang()
end

function FestivalActHappyHitBallViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHappyHitBallViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHappyHitBallViewNew_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FestivalActHappyHitBallViewNew_ui

