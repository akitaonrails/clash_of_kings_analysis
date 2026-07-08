----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local DetailConfigCell_ui = class("DetailConfigCell_ui")

--#ui propertys


--#function
function DetailConfigCell_ui:create(owner, viewType, paramTable)
	local ret = DetailConfigCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("DetailConfigCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DetailConfigCell_ui:initLang()
end

function DetailConfigCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DetailConfigCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DetailConfigCell_ui

