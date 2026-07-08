----------------------------
-- Author: Elex
-- Date: 2025-04-03 Thursday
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
local integrateDragonGiftView_ui = class("integrateDragonGiftView_ui")

--#ui propertys


--#function
function integrateDragonGiftView_ui:create(owner, viewType, paramTable)
	local ret = integrateDragonGiftView_ui.new()
	CustomUtility:LoadUi("integrateDragonGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateDragonGiftView_ui:initLang()
end

function integrateDragonGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDragonGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateDragonGiftView_ui:onBlackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBlackClick", pSender, event)
end

function integrateDragonGiftView_ui:onBlueClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBlueClick", pSender, event)
end

function integrateDragonGiftView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function integrateDragonGiftView_ui:onClickBtnAvatar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAvatar", pSender, event)
end

function integrateDragonGiftView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.dragonGift.integrateDragonGiftCell", 1, 6, "integrateDragonGiftCell")
	TableViewSmoker:createView(self, "m_listTableView1", "game.WelfareIntegrate.dragonGift.integrateDragonGiftCell", 1, 6, "integrateDragonGiftCell")
end

function integrateDragonGiftView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateDragonGiftView_ui

