----------------------------
-- Author: Elex
-- Date: 2021-03-17 Wednesday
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
local MonthFundRewardCell_ui = class("MonthFundRewardCell_ui")

--#ui propertys


--#function
function MonthFundRewardCell_ui:create(owner, viewType, paramTable)
	local ret = MonthFundRewardCell_ui.new()
	CustomUtility:LoadUi("MonthFundRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonthFundRewardCell_ui:initLang()
end

function MonthFundRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthFundRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MonthFundRewardCell_ui

