----------------------------
-- Author: Elex
-- Date: 2023-05-30 Tuesday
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
local BackServerInviteIconCell_ui = class("BackServerInviteIconCell_ui")

--#ui propertys


--#function
function BackServerInviteIconCell_ui:create(owner, viewType, paramTable)
	local ret = BackServerInviteIconCell_ui.new()
	CustomUtility:LoadUi("BackServerInviteIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BackServerInviteIconCell_ui:initLang()
end

function BackServerInviteIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerInviteIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BackServerInviteIconCell_ui

