----------------------------
-- Author: Elex
-- Date: 2024-06-25 Tuesday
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
local SkyCityScienceAllInfoCell_ui = class("SkyCityScienceAllInfoCell_ui")

--#ui propertys


--#function
function SkyCityScienceAllInfoCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityScienceAllInfoCell_ui.new()
	CustomUtility:LoadUi("SkyCityScienceAllInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityScienceAllInfoCell_ui:initLang()
end

function SkyCityScienceAllInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityScienceAllInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityScienceAllInfoCell_ui

