----------------------------
-- Author: Elex
-- Date: 2017-06-01 16:07:20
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
local DragonShopView_ui = class("DragonShopView_ui")

--#ui propertys


--#function
function DragonShopView_ui:create(owner, viewType)
	local ret = DragonShopView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("DragonShopView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function DragonShopView_ui:initLang()
end

function DragonShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonShopView_ui:onRefreshClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRefreshClick", pSender, event)
end

function DragonShopView_ui:onGoldButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoldButton", pSender, event)
end

function DragonShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragon.DragonShopCell", 1, 12, "DragonShopCell")
end

function DragonShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonShopView_ui

