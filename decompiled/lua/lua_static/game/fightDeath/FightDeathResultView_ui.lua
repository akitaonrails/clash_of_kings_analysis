----------------------------
-- Author: Elex
-- Date: 2020-03-16 Monday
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
local _ui = class("_ui")

--#ui propertys


--#function
function _ui:create(owner, viewType, paramTable)
	local ret = _ui.new()
	CustomUtility:LoadUi("FightDeathResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function _ui:initLang()
end

function _ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function _ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return _ui

