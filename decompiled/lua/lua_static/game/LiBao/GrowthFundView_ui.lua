----------------------------
-- Author: Elex
-- Date: 2018-06-04 Monday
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
local GrowthFundView_ui = class("GrowthFundView_ui")

--#ui propertys


--#function
function GrowthFundView_ui:create(owner, viewType, paramTable)
	local ret = GrowthFundView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("GrowthFundView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GrowthFundView_ui:initLang()
end

function GrowthFundView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GrowthFundView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GrowthFundView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function GrowthFundView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return GrowthFundView_ui

