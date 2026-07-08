----------------------------
-- Author: Elex
-- Date: 2017-07-05 18:42:45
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
local RaceSettingView_ui = class("RaceSettingView_ui")

--#ui propertys


--#function
function RaceSettingView_ui:create(owner, viewType)
	local ret = RaceSettingView_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("RaceSettingView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function RaceSettingView_ui:initLang()
end

function RaceSettingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RaceSettingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RaceSettingView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RaceSettingView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function RaceSettingView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function RaceSettingView_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

function RaceSettingView_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

function RaceSettingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_cellTable1", "game.civilization.raceSetting.RaceSettingIconCell", 0, 3, "RaceSettingIconCell")
	TableViewSmoker:createView(self, "m_cellTable2", "game.civilization.raceSetting.RaceSettingIconCell", 0, 2, "RaceSettingIconCell")
	TableViewSmoker:createView(self, "m_cellTable3", "game.civilization.raceSetting.RaceSettingIconCell", 0, 1, "RaceSettingIconCell")
end

function RaceSettingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RaceSettingView_ui

