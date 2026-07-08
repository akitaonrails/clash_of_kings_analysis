----------------------------
-- Author: Elex
-- Date: 2023-10-17 Tuesday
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
local PVERoleFightInfoCell_ui = class("PVERoleFightInfoCell_ui")

--#ui propertys


--#function
function PVERoleFightInfoCell_ui:create(owner, viewType, paramTable)
	local ret = PVERoleFightInfoCell_ui.new()
	CustomUtility:LoadUi("PVERoleFightInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVERoleFightInfoCell_ui:initLang()
end

function PVERoleFightInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERoleFightInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PVERoleFightInfoCell_ui

