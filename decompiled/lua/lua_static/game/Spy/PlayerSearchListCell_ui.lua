----------------------------
-- Author: Elex
-- Date: 2017-08-21 Monday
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
local PlayerSearchListCell_ui = class("PlayerSearchListCell_ui")

--#ui propertys


--#function
function PlayerSearchListCell_ui:create(owner, viewType)
	local ret = PlayerSearchListCell_ui.new()
	CustomUtility:LoadUi("PlayerSearchListCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlayerSearchListCell_ui:initLang()
end

function PlayerSearchListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerSearchListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PlayerSearchListCell_ui

