----------------------------
-- Author: Elex
-- Date: 2018-11-08 Thursday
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
local OneKeyBuffSelectDetailCell_ui = class("OneKeyBuffSelectDetailCell_ui")

--#ui propertys


--#function
function OneKeyBuffSelectDetailCell_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffSelectDetailCell_ui.new()
	CustomUtility:LoadUi("OneKeyBuffSelectDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OneKeyBuffSelectDetailCell_ui:initLang()
end

function OneKeyBuffSelectDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffSelectDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneKeyBuffSelectDetailCell_ui:onUnSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnSelectClick", pSender, event)
end

function OneKeyBuffSelectDetailCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

return OneKeyBuffSelectDetailCell_ui

