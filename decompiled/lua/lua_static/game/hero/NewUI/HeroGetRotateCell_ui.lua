----------------------------
-- Author: Elex
-- Date: 2017-05-26 15:48:28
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
local HeroGetRotateCell_ui = class("HeroGetRotateCell_ui")

--#ui propertys


--#function
function HeroGetRotateCell_ui:create(owner, viewType)
	local ret = HeroGetRotateCell_ui.new()
	CustomUtility:LoadUi("HeroGetRotateCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroGetRotateCell_ui:initLang()
end

function HeroGetRotateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroGetRotateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroGetRotateCell_ui

