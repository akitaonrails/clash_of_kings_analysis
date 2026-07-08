----------------------------
-- Author: Elex
-- Date: 2018-01-10 Wednesday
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
local HeroLuckDrawRewardCell_ui = class("HeroLuckDrawRewardCell_ui")

--#ui propertys


--#function
function HeroLuckDrawRewardCell_ui:create(owner, viewType)
	local ret = HeroLuckDrawRewardCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("HeroLuckDrawRewardCell.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroLuckDrawRewardCell_ui:initLang()
end

function HeroLuckDrawRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroLuckDrawRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroLuckDrawRewardCell_ui

