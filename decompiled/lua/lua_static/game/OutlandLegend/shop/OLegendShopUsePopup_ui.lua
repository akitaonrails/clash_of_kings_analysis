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
local OLegendShopUsePopup_ui = class("OLegendShopUsePopup_ui")

--#ui propertys


--#function
function OLegendShopUsePopup_ui:create(owner, viewType, paramTable)
	local ret = OLegendShopUsePopup_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("OLegendShopUsePopup.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendShopUsePopup_ui:initLang()
end

function OLegendShopUsePopup_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendShopUsePopup_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendShopUsePopup_ui:closeSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "closeSelf", pSender, event)
end

function OLegendShopUsePopup_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function OLegendShopUsePopup_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function OLegendShopUsePopup_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

return OLegendShopUsePopup_ui

