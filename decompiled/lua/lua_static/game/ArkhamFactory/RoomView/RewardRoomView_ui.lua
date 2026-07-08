----------------------------
-- Author: Elex
-- Date: 2024-01-30 Tuesday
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
local RewardRoomView_ui = class("RewardRoomView_ui")

--#ui propertys


--#function
function RewardRoomView_ui:create(owner, viewType, paramTable)
	local ret = RewardRoomView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RewardRoomView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RewardRoomView_ui:initLang()
end

function RewardRoomView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardRoomView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RewardRoomView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return RewardRoomView_ui

