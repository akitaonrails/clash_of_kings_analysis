----------------------------
-- Author: Elex
-- Date: 2020-10-26 Monday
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
local RoomSetView_ui = class("RoomSetView_ui")

--#ui propertys


--#function
function RoomSetView_ui:create(owner, viewType, paramTable)
	local ret = RoomSetView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRoomSetView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomSetView_ui:initLang()
	LabelSmoker:setText(self.m_nameText, "52034536")
	LabelSmoker:setText(self.m_pLabelTTF41, "52034539")
	LabelSmoker:setText(self.m_pLabelTTF40, "52034538")
	LabelSmoker:setText(self.m_filterText3, "52034551")
	ButtonSmoker:setText(self.m_okBtn, "confirm")
end

function RoomSetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomSetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomSetView_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

function RoomSetView_ui:onClickFilter3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter3", pSender, event)
end

return RoomSetView_ui

