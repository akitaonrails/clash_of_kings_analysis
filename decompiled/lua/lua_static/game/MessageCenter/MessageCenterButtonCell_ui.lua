----------------------------
-- Author: Elex
-- Date: 2020-09-22 Tuesday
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
local MessageCenterButtonCell_ui = class("MessageCenterButtonCell_ui")

--#ui propertys


--#function
function MessageCenterButtonCell_ui:create(owner, viewType, paramTable)
	local ret = MessageCenterButtonCell_ui.new()
	CustomUtility:LoadUi("MessageCenterButtonCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MessageCenterButtonCell_ui:initLang()
end

function MessageCenterButtonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MessageCenterButtonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MessageCenterButtonCell_ui

