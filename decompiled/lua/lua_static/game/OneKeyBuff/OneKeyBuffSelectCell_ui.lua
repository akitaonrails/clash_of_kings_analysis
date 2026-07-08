----------------------------
-- Author: Elex
-- Date: 2018-11-12 Monday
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
local OneKeyBuffSelectCell_ui = class("OneKeyBuffSelectCell_ui")

--#ui propertys


--#function
function OneKeyBuffSelectCell_ui:create(owner, viewType, paramTable)
	local ret = OneKeyBuffSelectCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("OneKeyBuffSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OneKeyBuffSelectCell_ui:initLang()
end

function OneKeyBuffSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneKeyBuffSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneKeyBuffSelectCell_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

return OneKeyBuffSelectCell_ui

