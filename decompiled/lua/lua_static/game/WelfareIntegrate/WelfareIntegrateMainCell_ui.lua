----------------------------
-- Author: Elex
-- Date: 2023-07-18 Tuesday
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
local WelfareIntegrateMainCell_ui = class("WelfareIntegrateMainCell_ui")

--#ui propertys


--#function
function WelfareIntegrateMainCell_ui:create(owner, viewType, paramTable)
	local ret = WelfareIntegrateMainCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WelfareIntegrateMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WelfareIntegrateMainCell_ui:initLang()
end

function WelfareIntegrateMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareIntegrateMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WelfareIntegrateMainCell_ui

