----------------------------
-- Author: Elex
-- Date: 2019-07-08 Monday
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
local RacingBattle_ui = class("RacingBattle_ui")

--#ui propertys


--#function
function RacingBattle_ui:create(owner, viewType, paramTable)
	local ret = RacingBattle_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RacingBattle.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RacingBattle_ui:initLang()
end

function RacingBattle_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingBattle_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingBattle_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function RacingBattle_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return RacingBattle_ui

