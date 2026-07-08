----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local BuyPackgeDailyNewView_ui = class("BuyPackgeDailyNewView_ui")

--#ui propertys


--#function
function BuyPackgeDailyNewView_ui:create(owner, viewType, paramTable)
	local ret = BuyPackgeDailyNewView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BuyPackgeDailyNewView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BuyPackgeDailyNewView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelGetFree, "137702")
end

function BuyPackgeDailyNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyPackgeDailyNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BuyPackgeDailyNewView_ui:onFreeBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFreeBoxBtn", pSender, event)
end

function BuyPackgeDailyNewView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function BuyPackgeDailyNewView_ui:onControlButton23(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton23", pSender, event)
end

function BuyPackgeDailyNewView_ui:onClickWish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWish", pSender, event)
end

function BuyPackgeDailyNewView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView19", "untitled.BuyPackgeDailyNewCell", 2, 5, "BuyPackgeDailyNewCell")
end

function BuyPackgeDailyNewView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BuyPackgeDailyNewView_ui

