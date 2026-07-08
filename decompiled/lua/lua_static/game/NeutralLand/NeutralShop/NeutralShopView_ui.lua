----------------------------
-- Author: Elex
-- Date: 2017-04-25 14:14:28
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
local NeutralShopView_ui = class("NeutralShopView_ui")

--#ui propertys


--#function
function NeutralShopView_ui:create(owner, viewType)
	local ret = NeutralShopView_ui.new()
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 514, true)
	CustomUtility:LoadUi("NeutralShopView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function NeutralShopView_ui:initLang()
end

function NeutralShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NeutralShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NeutralShopView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function NeutralShopView_ui:onGetPointBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetPointBtnClick", pSender, event)
end

function NeutralShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "game.NeutralLand.NeutralShop.NeutralShopCell", 1, 10, "NeutralShopCell")
end

function NeutralShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NeutralShopView_ui

