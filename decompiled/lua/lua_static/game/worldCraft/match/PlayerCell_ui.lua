----------------------------
-- Author: Elex
-- Date: 2020-07-21 Tuesday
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
local PlayerCell_ui = class("PlayerCell_ui")

--#ui propertys


--#function
function PlayerCell_ui:create(owner, viewType, paramTable)
	local ret = PlayerCell_ui.new()
	CustomUtility:LoadUi("WorldCraftPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PlayerCell_ui:initLang()
end

function PlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlayerCell_ui:onClickIcon(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIcon", pSender, event)
end

return PlayerCell_ui

