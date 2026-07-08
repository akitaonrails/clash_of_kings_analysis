----------------------------
-- Author: Elex
-- Date: 2017-09-06 20:49:35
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
local OnePurchaseRecord_ui = class("OnePurchaseRecord_ui")

--#ui propertys


--#function
function OnePurchaseRecord_ui:create(owner, viewType)
	local ret = OnePurchaseRecord_ui.new()
	CustomUtility:LoadUi("OnePurchaseRecord.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function OnePurchaseRecord_ui:initLang()
end

function OnePurchaseRecord_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnePurchaseRecord_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OnePurchaseRecord_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function OnePurchaseRecord_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.OnePurchaseActivity.OnePurchaseRecordCell", 1, 10, "OnePurchaseRecordCell")
end

function OnePurchaseRecord_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OnePurchaseRecord_ui

