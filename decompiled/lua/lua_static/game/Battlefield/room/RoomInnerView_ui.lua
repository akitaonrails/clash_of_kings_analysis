----------------------------
-- Author: Elex
-- Date: 2021-09-10 Friday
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
local RoomInnerView_ui = class("RoomInnerView_ui")

--#ui propertys


--#function
function RoomInnerView_ui:create(owner, viewType, paramTable)
	local ret = RoomInnerView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("BattlefieldInnerRoomView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RoomInnerView_ui:initLang()
	LabelSmoker:setText(self.m_warningText, "52145724")
	LabelSmoker:setText(self.m_autoText, "52145750")
	LabelSmoker:setText(self.m_pLabelTTF51, "52098320")
	LabelSmoker:setText(self.m_labelTitle, "3200000")
	ButtonSmoker:setText(self.m_startBtn, "52098311")
	ButtonSmoker:setText(self.m_setBtn, "52145809")
	ButtonSmoker:setText(self.m_cancelBtn, "52098321")
end

function RoomInnerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomInnerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomInnerView_ui:onClickStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStart", pSender, event)
end

function RoomInnerView_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

function RoomInnerView_ui:onClickPre(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPre", pSender, event)
end

function RoomInnerView_ui:onClickNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext", pSender, event)
end

function RoomInnerView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function RoomInnerView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function RoomInnerView_ui:onClickReturn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReturn", pSender, event)
end

function RoomInnerView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Battlefield.room.RoomPlayerCell", 1, 4, "BattlefieldRoomPlayerCell")
end

function RoomInnerView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoomInnerView_ui

