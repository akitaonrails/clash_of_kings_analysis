----------------------------
-- Author: Elex
-- Date: 2021-03-09 Tuesday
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
local HeroRecommendEquipCell_ui = class("HeroRecommendEquipCell_ui")

--#ui propertys


--#function
function HeroRecommendEquipCell_ui:create(owner, viewType, paramTable)
	local ret = HeroRecommendEquipCell_ui.new()
	CustomUtility:LoadUi("HeroRecommendEquipCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroRecommendEquipCell_ui:initLang()
end

function HeroRecommendEquipCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecommendEquipCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroRecommendEquipCell_ui

