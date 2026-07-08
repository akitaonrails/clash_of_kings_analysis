----------------------------
-- Author: Elex
-- Date: 2025-05-19 Monday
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
local integrateGrowthFundView_ui = class("integrateGrowthFundView_ui")

--#ui propertys


--#function
function integrateGrowthFundView_ui:create(owner, viewType, paramTable)
	local ret = integrateGrowthFundView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("integrateGrowthFundView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateGrowthFundView_ui:initLang()
end

function integrateGrowthFundView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGrowthFundView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateGrowthFundView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return integrateGrowthFundView_ui

