----------------------------
-- Author: Elex
-- Date: 2025-09-28 Sunday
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
local ChangeServer2025InviteCell_ui = class("ChangeServer2025InviteCell_ui")

--#ui propertys


--#function
function ChangeServer2025InviteCell_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025InviteCell_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:LoadUi("ChangeServer2025InviteCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025InviteCell_ui:initLang()
end

function ChangeServer2025InviteCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025InviteCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025InviteCell_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

return ChangeServer2025InviteCell_ui

