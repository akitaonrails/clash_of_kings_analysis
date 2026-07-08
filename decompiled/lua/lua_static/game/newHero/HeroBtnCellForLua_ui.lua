----------------------------
-- Author: Elex
-- Date: 2018-03-04 Sunday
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
local HeroBtnCellForLua_ui = class("HeroBtnCellForLua_ui")

--#ui propertys


--#function
function HeroBtnCellForLua_ui:create(owner, viewType)
	local ret = HeroBtnCellForLua_ui.new()
	CustomUtility:LoadUi("HeroBtnCellForLua.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBtnCellForLua_ui:initLang()
end

function HeroBtnCellForLua_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBtnCellForLua_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroBtnCellForLua_ui

