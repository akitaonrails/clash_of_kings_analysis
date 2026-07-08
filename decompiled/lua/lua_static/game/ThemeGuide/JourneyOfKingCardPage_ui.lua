----------------------------
-- Author: Elex
-- Date: 2022-12-02 Friday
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
local JourneyOfKingCardPage_ui = class("JourneyOfKingCardPage_ui")

--#ui propertys


--#function
function JourneyOfKingCardPage_ui:create(owner, viewType, paramTable)
	local ret = JourneyOfKingCardPage_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("JourneyOfKingCardPage.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function JourneyOfKingCardPage_ui:initLang()
end

function JourneyOfKingCardPage_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function JourneyOfKingCardPage_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return JourneyOfKingCardPage_ui

