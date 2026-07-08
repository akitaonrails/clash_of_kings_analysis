----------------------------
-- Author: Elex
-- Date: 2024-12-24 Tuesday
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
local OLegendShopUsePopup2_ui = class("OLegendShopUsePopup2_ui")

--#ui propertys


--#function
function OLegendShopUsePopup2_ui:create(owner, viewType, paramTable)
	local ret = OLegendShopUsePopup2_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendShopUsePopup2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendShopUsePopup2_ui:initLang()
end

function OLegendShopUsePopup2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendShopUsePopup2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendShopUsePopup2_ui:closeSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "closeSelf", pSender, event)
end

function OLegendShopUsePopup2_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function OLegendShopUsePopup2_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function OLegendShopUsePopup2_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

return OLegendShopUsePopup2_ui

