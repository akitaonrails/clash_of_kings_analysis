----------------------------
-- Author: Elex
-- Date: 2020-01-09 Thursday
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
local MustBuyDailyLiabaoCell_ui = class("MustBuyDailyLiabaoCell_ui")

--#ui propertys


--#function
function MustBuyDailyLiabaoCell_ui:create(owner, viewType, paramTable)
	local ret = MustBuyDailyLiabaoCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MustBuyDailyLibaoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MustBuyDailyLiabaoCell_ui:initLang()
end

function MustBuyDailyLiabaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MustBuyDailyLiabaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MustBuyDailyLiabaoCell_ui

