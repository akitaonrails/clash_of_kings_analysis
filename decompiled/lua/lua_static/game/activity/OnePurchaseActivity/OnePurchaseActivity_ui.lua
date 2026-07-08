----------------------------
-- Author: Elex
-- Date: 2017-09-06 21:11:28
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
local OnePurchaseActivity_ui = class("OnePurchaseActivity_ui")

--#ui propertys


--#function
function OnePurchaseActivity_ui:create(owner, viewType)
	local ret = OnePurchaseActivity_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("OnePurchaseActivity.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function OnePurchaseActivity_ui:initLang()
end

function OnePurchaseActivity_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnePurchaseActivity_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OnePurchaseActivity_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function OnePurchaseActivity_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView2", "game.activity.OnePurchaseActivity.OnePurchaseCell", 1, 1, "OnePurchaseCell")
end

function OnePurchaseActivity_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OnePurchaseActivity_ui

