----------------------------
-- Author: Elex
-- Date: 2018-06-14 Thursday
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
local HeroTowerCleanCell_v2_ui = class("HeroTowerCleanCell_v2_ui")

--#ui propertys


--#function
function HeroTowerCleanCell_v2_ui:create(owner, viewType, paramTable)
	local ret = HeroTowerCleanCell_v2_ui.new()
	CustomUtility:LoadUi("HeroTowerCleanCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroTowerCleanCell_v2_ui:initLang()
end

function HeroTowerCleanCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTowerCleanCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroTowerCleanCell_v2_ui

