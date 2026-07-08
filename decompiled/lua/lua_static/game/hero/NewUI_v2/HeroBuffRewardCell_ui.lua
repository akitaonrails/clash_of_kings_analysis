----------------------------
-- Author: Elex
-- Date: 2019-01-04 Friday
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
local HeroBuffRewardCell_ui = class("HeroBuffRewardCell_ui")

--#ui propertys


--#function
function HeroBuffRewardCell_ui:create(owner, viewType, paramTable)
	local ret = HeroBuffRewardCell_ui.new()
	CustomUtility:LoadUi("HeroBuffRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBuffRewardCell_ui:initLang()
end

function HeroBuffRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBuffRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroBuffRewardCell_ui

