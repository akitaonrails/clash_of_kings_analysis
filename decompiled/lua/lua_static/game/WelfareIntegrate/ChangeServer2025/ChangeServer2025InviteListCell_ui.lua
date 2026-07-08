----------------------------
-- Author: Elex
-- Date: 2025-10-16 Thursday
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
local ChangeServer2025InviteListCell_ui = class("ChangeServer2025InviteListCell_ui")

--#ui propertys


--#function
function ChangeServer2025InviteListCell_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025InviteListCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChangeServer2025InviteListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025InviteListCell_ui:initLang()
end

function ChangeServer2025InviteListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025InviteListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025InviteListCell_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

function ChangeServer2025InviteListCell_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

return ChangeServer2025InviteListCell_ui

