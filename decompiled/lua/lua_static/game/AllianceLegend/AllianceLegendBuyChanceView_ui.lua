----------------------------
-- Author: Elex
-- Date: 2018-03-18 Sunday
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
local AllianceLegendBuyChanceView_ui = class("AllianceLegendBuyChanceView_ui")

--#ui propertys


--#function
function AllianceLegendBuyChanceView_ui:create(owner, viewType)
	local ret = AllianceLegendBuyChanceView_ui.new()
	CustomUtility:LoadUi("AllianceLegendBuyChanceView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceLegendBuyChanceView_ui:initLang()
end

function AllianceLegendBuyChanceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendBuyChanceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendBuyChanceView_ui:onCancelBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelBtnClick", pSender, event)
end

function AllianceLegendBuyChanceView_ui:onBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtnClick", pSender, event)
end

return AllianceLegendBuyChanceView_ui

