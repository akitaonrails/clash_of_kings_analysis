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
local HeroAwakenTrialBuffCell_ui = class("HeroAwakenTrialBuffCell_ui")

--#ui propertys


--#function
function HeroAwakenTrialBuffCell_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakenTrialBuffCell_ui.new()
	CustomUtility:LoadUi("HeroAwakenTrialBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakenTrialBuffCell_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "138082")
	LabelSmoker:setText(self.m_lblDes, "138082")
end

function HeroAwakenTrialBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakenTrialBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroAwakenTrialBuffCell_ui

