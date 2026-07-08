----------------------------
-- Author: Elex
-- Date: 2025-03-19 Wednesday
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
local OLegendShopCell_ui = class("OLegendShopCell_ui")

--#ui propertys


--#function
function OLegendShopCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendShopCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendShopCell_ui:initLang()
	LabelSmoker:setText(self.m_subTitle1, "52791974")
	LabelSmoker:setText(self.m_subTitle2, "52791974")
end

function OLegendShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendShopCell_ui:onBugClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBugClick", pSender, event)
end

return OLegendShopCell_ui

