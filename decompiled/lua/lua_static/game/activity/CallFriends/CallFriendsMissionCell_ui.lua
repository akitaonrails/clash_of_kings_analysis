----------------------------
-- Author: Elex
-- Date: 2019-02-27 Wednesday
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
local CallFriendsMissionCell_ui = class("CallFriendsMissionCell_ui")

--#ui propertys


--#function
function CallFriendsMissionCell_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsMissionCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("CallFriendsMissionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CallFriendsMissionCell_ui:initLang()
end

function CallFriendsMissionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsMissionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsMissionCell_ui:onClickTaskDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaskDetail", pSender, event)
end

return CallFriendsMissionCell_ui

