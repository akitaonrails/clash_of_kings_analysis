----------------------------
-- Author: Elex
-- Date: 2020-09-27 Sunday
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
local RoomEntryView_ui = class("RoomEntryView_ui")

--#ui propertys


--#function
function RoomEntryView_ui:create(owner, viewType, paramTable)
	local ret = RoomEntryView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRoomEntryView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomEntryView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF85, "52034507")
	LabelSmoker:setText(self.m_pLabelTTF86, "52034508")
	LabelSmoker:setText(self.m_pLabelTTF88, "52034509")
	LabelSmoker:setText(self.m_pLabelTTF90, "52034510")
	LabelSmoker:setText(self.m_titleTxt, "671071")
	ButtonSmoker:setText(self.m_roomBtn, "52034512")
	ButtonSmoker:setText(self.m_rankBtn, "52034511")
end

function RoomEntryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomEntryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomEntryView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function RoomEntryView_ui:onClickRoom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRoom", pSender, event)
end

function RoomEntryView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

return RoomEntryView_ui

