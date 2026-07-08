----------------------------
-- Author: Elex
-- Date: 2019-02-26 Tuesday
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
local FesActInviteNewPlayerCell_ui = class("FesActInviteNewPlayerCell_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerCell_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerCell_ui.new()
	CustomUtility:LoadUi("FesActInviteNewPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FesActInviteNewPlayerCell_ui:initLang()
end

function FesActInviteNewPlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FesActInviteNewPlayerCell_ui

