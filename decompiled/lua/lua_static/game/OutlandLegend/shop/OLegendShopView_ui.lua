----------------------------
-- Author: Elex
-- Date: 2025-01-06 Monday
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
local OLegendShopView_ui = class("OLegendShopView_ui")

--#ui propertys


--#function
function OLegendShopView_ui:create(owner, viewType, paramTable)
	local ret = OLegendShopView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendShopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendShopView_ui:initLang()
	LabelSmoker:setText(self.m_lbTip, "149254")
end

function OLegendShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendShopView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function OLegendShopView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function OLegendShopView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return OLegendShopView_ui

