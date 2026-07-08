----------------------------
-- Author: Elex
-- Date: 2021-11-11 Thursday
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
local HeroAwakenTrialLevelNode_ui = class("HeroAwakenTrialLevelNode_ui")

--#ui propertys


--#function
function HeroAwakenTrialLevelNode_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakenTrialLevelNode_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroAwakenTrialLevelNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakenTrialLevelNode_ui:initLang()
end

function HeroAwakenTrialLevelNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakenTrialLevelNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroAwakenTrialLevelNode_ui

