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
local WelfareActHappyHitBallCellNew_ui = class("WelfareActHappyHitBallCellNew_ui")

--#ui propertys


--#function
function WelfareActHappyHitBallCellNew_ui:create(owner, viewType, paramTable)
	local ret = WelfareActHappyHitBallCellNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WelfareActHappyHitBallCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WelfareActHappyHitBallCellNew_ui:initLang()
end

function WelfareActHappyHitBallCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareActHappyHitBallCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WelfareActHappyHitBallCellNew_ui

