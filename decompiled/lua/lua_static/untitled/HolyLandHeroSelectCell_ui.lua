----------------------------
-- Author: Elex
-- Date: 2025-07-02 Wednesday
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
local HolyLandHeroSelectCell_ui = class("HolyLandHeroSelectCell_ui")

--#ui propertys


--#function
function HolyLandHeroSelectCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandHeroSelectCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("HolyLandHeroSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandHeroSelectCell_ui:initLang()
	LabelSmoker:setText(self.m_useLab, "173148")
end

function HolyLandHeroSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandHeroSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandHeroSelectCell_ui

