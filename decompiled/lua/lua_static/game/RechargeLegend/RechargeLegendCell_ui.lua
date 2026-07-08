----------------------------
-- Author: Elex
-- Date: 2019-01-02 Wednesday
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
local RechargeLegendCell_ui = class("RechargeLegendCell_ui")

--#ui propertys


--#function
function RechargeLegendCell_ui:create(owner, viewType, paramTable)
	local ret = RechargeLegendCell_ui.new()
	CustomUtility:LoadUi("RechargeLegendCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeLegendCell_ui:initLang()
end

function RechargeLegendCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeLegendCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeLegendCell_ui:onClickChargeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChargeBtn", pSender, event)
end

return RechargeLegendCell_ui

