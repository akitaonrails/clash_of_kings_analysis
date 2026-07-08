----------------------------
-- Author: Elex
-- Date: 2018-12-20 Thursday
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
local PveHeroSelectCell_2_ui = class("PveHeroSelectCell_2_ui")

--#ui propertys


--#function
function PveHeroSelectCell_2_ui:create(owner, viewType, paramTable)
	local ret = PveHeroSelectCell_2_ui.new()
	CustomUtility:LoadUi("PveHeroSelectCell_2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PveHeroSelectCell_2_ui:initLang()
end

function PveHeroSelectCell_2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PveHeroSelectCell_2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PveHeroSelectCell_2_ui

