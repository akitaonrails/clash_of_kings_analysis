----------------------------
-- Author: Elex
-- Date: 2018-03-08 Thursday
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
local HeroEventCell_ui = class("HeroEventCell_ui")

--#ui propertys


--#function
function HeroEventCell_ui:create(owner, viewType)
	local ret = HeroEventCell_ui.new()
	CustomUtility:LoadUi("HeroEventCellForLua.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroEventCell_ui:initLang()
end

function HeroEventCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroEventCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroEventCell_ui

