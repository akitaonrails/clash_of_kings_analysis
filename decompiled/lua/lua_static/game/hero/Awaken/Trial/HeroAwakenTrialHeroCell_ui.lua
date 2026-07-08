----------------------------
-- Author: Elex
-- Date: 2021-11-10 Wednesday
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
local HeroAwakenTrialHeroCell_ui = class("HeroAwakenTrialHeroCell_ui")

--#ui propertys


--#function
function HeroAwakenTrialHeroCell_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakenTrialHeroCell_ui.new()
	CustomUtility:LoadUi("HeroAwakenTrialHeroCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakenTrialHeroCell_ui:initLang()
end

function HeroAwakenTrialHeroCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakenTrialHeroCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroAwakenTrialHeroCell_ui

