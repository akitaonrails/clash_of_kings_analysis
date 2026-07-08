----------------------------
-- Author: Elex
-- Date: 2017-05-05 11:49:17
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
local HeroTowerCleanCell_ui = class("HeroTowerCleanCell_ui")

--#ui propertys


--#function
function HeroTowerCleanCell_ui:create(owner, viewType)
	local ret = HeroTowerCleanCell_ui.new()
	CustomUtility:LoadUi("HeroTowerCleanCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroTowerCleanCell_ui:initLang()
end

function HeroTowerCleanCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroTowerCleanCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroTowerCleanCell_ui

