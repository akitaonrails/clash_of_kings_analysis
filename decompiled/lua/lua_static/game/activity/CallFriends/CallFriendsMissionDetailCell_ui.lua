----------------------------
-- Author: Elex
-- Date: 2019-03-06 Wednesday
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
local CallFriendsMissionDetailCell_ui = class("CallFriendsMissionDetailCell_ui")

--#ui propertys


--#function
function CallFriendsMissionDetailCell_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsMissionDetailCell_ui.new()
	CustomUtility:LoadUi("CallFriendsMissionDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CallFriendsMissionDetailCell_ui:initLang()
end

function CallFriendsMissionDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsMissionDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsMissionDetailCell_ui:onClickRemind(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRemind", pSender, event)
end

return CallFriendsMissionDetailCell_ui

