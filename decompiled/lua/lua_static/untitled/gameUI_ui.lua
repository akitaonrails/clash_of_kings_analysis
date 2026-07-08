----------------------------
-- Author: Elex
-- Date: 2026-05-15 Friday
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
local gameUI_ui = class("gameUI_ui")

--#ui propertys


--#function
function gameUI_ui:create(owner, viewType, paramTable)
	local ret = gameUI_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(888, true)
	CustomUtility:DoRes(22, true)
	CustomUtility:LoadUi("gameUI.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function gameUI_ui:initLang()
end

function gameUI_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function gameUI_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function gameUI_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function gameUI_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function gameUI_ui:onEquipCrtBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEquipCrtBtnClick", pSender, event)
end

function gameUI_ui:onEquipBagBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEquipBagBtnClick", pSender, event)
end

function gameUI_ui:onCalSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCalSubClick", pSender, event)
end

function gameUI_ui:onKnightBagBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKnightBagBtnClick", pSender, event)
end

function gameUI_ui:onKnightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKnightBtnClick", pSender, event)
end

function gameUI_ui:onWriteMailBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWriteMailBtnClick", pSender, event)
end

function gameUI_ui:onDelMailOPClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelMailOPClick", pSender, event)
end

function gameUI_ui:onCancelDelMailClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelDelMailClick", pSender, event)
end

function gameUI_ui:onDelAllMailClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelAllMailClick", pSender, event)
end

function gameUI_ui:onGoldBuyBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoldBuyBtnClick", pSender, event)
end

function gameUI_ui:onClickEditChatRoom(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEditChatRoom", pSender, event)
end

function gameUI_ui:onGoldBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoldBtnClick", pSender, event)
end

function gameUI_ui:onLongJingBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLongJingBtnClick", pSender, event)
end

function gameUI_ui:onGoldBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoldBtnClick", pSender, event)
end

function gameUI_ui:onWorldFindClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWorldFindClick", pSender, event)
end

function gameUI_ui:onBarrageOnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBarrageOnClick", pSender, event)
end

function gameUI_ui:onBarrageCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBarrageCloseClick", pSender, event)
end

function gameUI_ui:onBarrageSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBarrageSend", pSender, event)
end

function gameUI_ui:onBtnChapterTasksBookClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnChapterTasksBookClick", pSender, event)
end

function gameUI_ui:onCDExpansion(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCDExpansion", pSender, event)
end

function gameUI_ui:onCloseNodeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseNodeClick", pSender, event)
end

return gameUI_ui

