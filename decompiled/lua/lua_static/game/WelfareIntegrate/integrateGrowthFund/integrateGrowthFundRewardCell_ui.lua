----------------------------
-- Author: Elex
-- Date: 2018-05-23 Wednesday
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
local integrateGrowthFundRewardCell_ui = class("integrateGrowthFundRewardCell_ui")

--#ui propertys


--#function
function integrateGrowthFundRewardCell_ui:create(owner, viewType, paramTable)
	local ret = integrateGrowthFundRewardCell_ui.new()
	CustomUtility:LoadUi("integrateGrowthFundRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateGrowthFundRewardCell_ui:initLang()
end

function integrateGrowthFundRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateGrowthFundRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateGrowthFundRewardCell_ui:onBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtnClick", pSender, event)
end

return integrateGrowthFundRewardCell_ui

