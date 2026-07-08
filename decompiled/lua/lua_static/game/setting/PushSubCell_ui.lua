----------------------------
-- Author: Elex
-- Date: 2020-06-15 Monday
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
local PushSubCell_ui = class("PushSubCell_ui")

--#ui propertys


--#function
function PushSubCell_ui:create(owner, viewType, paramTable)
	local ret = PushSubCell_ui.new()
	CustomUtility:LoadUi("PushSubCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PushSubCell_ui:initLang()
end

function PushSubCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PushSubCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PushSubCell_ui

