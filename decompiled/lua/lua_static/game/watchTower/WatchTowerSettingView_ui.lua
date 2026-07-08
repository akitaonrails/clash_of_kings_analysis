----------------------------
-- Author: Elex
-- Date: 2020-12-08 Tuesday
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
local WatchTowerSettingView_ui = class("WatchTowerSettingView_ui")

--#ui propertys


--#function
function WatchTowerSettingView_ui:create(owner, viewType, paramTable)
	local ret = WatchTowerSettingView_ui.new()
	CustomUtility:LoadUi("WatchTowerSettingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WatchTowerSettingView_ui:initLang()
	LabelSmoker:setText(self.m_lblDes1, "52013821")
	LabelSmoker:setText(self.m_lblDes2, "52013822")
	LabelSmoker:setText(self.m_lblDes3, "52013823")
	LabelSmoker:setText(self.m_desLabel1, "52013819")
	LabelSmoker:setText(self.m_desLabel2, "52013820")
	LabelSmoker:setText(self.m_pLabel2, "5504353")
	ButtonSmoker:setText(self.m_btnNext, "9201359")
end

function WatchTowerSettingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WatchTowerSettingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WatchTowerSettingView_ui:onClickNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNext", pSender, event)
end

function WatchTowerSettingView_ui:onClickChooseBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn1", pSender, event)
end

function WatchTowerSettingView_ui:onClickChooseBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn2", pSender, event)
end

function WatchTowerSettingView_ui:onClickChooseLvBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseLvBtn", pSender, event)
end

function WatchTowerSettingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.watchTower.WatchTowerSettingCell", 1, 4, "WatchTowerSettingCell")
end

function WatchTowerSettingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WatchTowerSettingView_ui

