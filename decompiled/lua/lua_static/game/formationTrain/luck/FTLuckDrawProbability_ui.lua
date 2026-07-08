----------------------------
-- Author: Elex
-- Date: 2021-04-15 Thursday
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
local FTLuckDrawProbability_ui = class("FTLuckDrawProbability_ui")

--#ui propertys


--#function
function FTLuckDrawProbability_ui:create(owner, viewType, paramTable)
	local ret = FTLuckDrawProbability_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FTLuckDrawProbability.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTLuckDrawProbability_ui:initLang()
end

function FTLuckDrawProbability_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTLuckDrawProbability_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FTLuckDrawProbability_ui

