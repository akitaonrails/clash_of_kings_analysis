----------------------------
-- Author: Elex
-- Date: 2020-05-14 Thursday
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
local ChangeFlagCell_ui = class("ChangeFlagCell_ui")

--#ui propertys


--#function
function ChangeFlagCell_ui:create(owner, viewType, paramTable)
	local ret = ChangeFlagCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:LoadUi("ChangeFlagCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeFlagCell_ui:initLang()
end

function ChangeFlagCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeFlagCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChangeFlagCell_ui

