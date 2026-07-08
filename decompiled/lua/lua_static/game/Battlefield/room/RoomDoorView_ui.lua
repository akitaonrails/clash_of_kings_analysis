----------------------------
-- Author: Elex
-- Date: 2021-10-11 Monday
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
local RoomDoorView_ui = class("RoomDoorView_ui")

--#ui propertys


--#function
function RoomDoorView_ui:create(owner, viewType, paramTable)
	local ret = RoomDoorView_ui.new()
	CustomUtility:LoadUi("BattlefieldRoomDoorView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomDoorView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF84, "108100")
	LabelSmoker:setText(self.m_pLabelTTF85, "52145783")
	LabelSmoker:setText(self.m_pLabelTTF57, "52145784")
	LabelSmoker:setText(self.m_labelTitle, "3200000")
	ButtonSmoker:setText(self.m_listBtn, "52098311")
end

function RoomDoorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomDoorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomDoorView_ui:onClickBtnPhase(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPhase", pSender, event)
end

function RoomDoorView_ui:onClickBtnPhaseInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPhaseInfo", pSender, event)
end

function RoomDoorView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function RoomDoorView_ui:onClickShop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShop", pSender, event)
end

function RoomDoorView_ui:onClickSeason(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSeason", pSender, event)
end

function RoomDoorView_ui:onClickList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickList", pSender, event)
end

function RoomDoorView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return RoomDoorView_ui

