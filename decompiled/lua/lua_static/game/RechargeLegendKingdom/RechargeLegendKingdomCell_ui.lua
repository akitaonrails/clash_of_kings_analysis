----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local RechargeLegendKingdomCell_ui = class("RechargeLegendKingdomCell_ui")

--#ui propertys


--#function
function RechargeLegendKingdomCell_ui:create(owner, viewType, paramTable)
	local ret = RechargeLegendKingdomCell_ui.new()
	CustomUtility:LoadUi("RechargeLegendKingdomCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeLegendKingdomCell_ui:initLang()
	LabelSmoker:setText(self.m_sentLabel, "9200713")
	LabelSmoker:setText(self.txt_btn, "9200742")
	LabelSmoker:setText(self.m_pLabelTTF27, "9200743")
	ButtonSmoker:setText(self.btn_Charge, "101313")
end

function RechargeLegendKingdomCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeLegendKingdomCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeLegendKingdomCell_ui:onClickChargeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChargeBtn", pSender, event)
end

return RechargeLegendKingdomCell_ui

