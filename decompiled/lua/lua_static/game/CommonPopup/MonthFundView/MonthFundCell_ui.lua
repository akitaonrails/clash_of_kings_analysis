----------------------------
-- Author: Elex
-- Date: 2018-05-10 Thursday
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
local MonthFundCell_ui = class("MonthFundCell_ui")

--#ui propertys


--#function
function MonthFundCell_ui:create(owner, viewType, paramTable)
	local ret = MonthFundCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("MonthFundCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonthFundCell_ui:initLang()
end

function MonthFundCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthFundCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MonthFundCell_ui

