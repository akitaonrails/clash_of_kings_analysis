----------------------------
-- Author: Elex
-- Date: 2024-06-21 Friday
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
local HeroGarrisonHeadCell_ui = class("HeroGarrisonHeadCell_ui")

--#ui propertys


--#function
function HeroGarrisonHeadCell_ui:create(owner, viewType, paramTable)
	local ret = HeroGarrisonHeadCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("HeroGarrisonHeadCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroGarrisonHeadCell_ui:initLang()
end

function HeroGarrisonHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGarrisonHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroGarrisonHeadCell_ui

