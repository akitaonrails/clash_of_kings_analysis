----------------------------
-- Author: Elex
-- Date: 2023-09-20 Wednesday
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
local HeiqishiBtnCell_ui = class("HeiqishiBtnCell_ui")

--#ui propertys


--#function
function HeiqishiBtnCell_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiBtnCell_ui.new()
	CustomUtility:LoadUi("HeiqishiBtnCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeiqishiBtnCell_ui:initLang()
end

function HeiqishiBtnCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiBtnCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeiqishiBtnCell_ui

