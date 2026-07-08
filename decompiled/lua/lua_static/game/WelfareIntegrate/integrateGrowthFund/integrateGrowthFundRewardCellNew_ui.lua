----------------------------
-- Author: Elex
-- Date: 2018-12-18 Tuesday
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
local integrateGrowthFundRewardCellNew_ui = class("integrateGrowthFundRewardCellNew_ui")

--#ui propertys


--#function
function integrateGrowthFundRewardCellNew_ui:create(owner, viewType, paramTable)
	local ret = integrateGrowthFundRewardCellNew_ui.new()
	CustomUtility:LoadUi("integrateGrowthFundRewardCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateGrowthFundRewardCellNew_ui:initLang()
end

function integrateGrowthFundRewardCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGrowthFundRewardCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateGrowthFundRewardCellNew_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return integrateGrowthFundRewardCellNew_ui

