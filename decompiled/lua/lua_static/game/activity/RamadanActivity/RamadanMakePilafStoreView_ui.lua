----------------------------
-- Author: Elex
-- Date: 2025-10-13 Monday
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
local RamadanMakePilafStoreView_ui = class("RamadanMakePilafStoreView_ui")

--#ui propertys


--#function
function RamadanMakePilafStoreView_ui:create(owner, viewType, paramTable)
	local ret = RamadanMakePilafStoreView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RamadanMakePilafStoreView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanMakePilafStoreView_ui:initLang()
	LabelSmoker:setText(self.m_labelNoCakeTip, "500038")
	LabelSmoker:setText(self.m_pLabelTittleR, "650036")
	LabelSmoker:setText(self.m_pLabelTittleM, "650035")
	LabelSmoker:setText(self.m_pLabelTittleL, "650034")
	ButtonSmoker:setText(self.m_btnSend, "500043")
	ButtonSmoker:setText(self.m_btnEat, "500039")
end

function RamadanMakePilafStoreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMakePilafStoreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMakePilafStoreView_ui:onBtnRecordClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRecordClick", pSender, event)
end

function RamadanMakePilafStoreView_ui:onBtnReceiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReceiveClick", pSender, event)
end

function RamadanMakePilafStoreView_ui:onBtnStoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick", pSender, event)
end

function RamadanMakePilafStoreView_ui:onSendBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSendBtnClick", pSender, event)
end

function RamadanMakePilafStoreView_ui:onEatBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEatBtnClick", pSender, event)
end

function RamadanMakePilafStoreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.RamadanActivity.RamadanMakePilafStoreCell", 1, 3, "RamadanMakePilafStoreCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.activity.RamadanActivity.RamadanMakePilafRecordCell", 1, 3, "RamadanMakePilafRecordCell")
	TableViewSmoker:createView(self, "m_listTableView3", "game.activity.RamadanActivity.RamadanMakePilafDisplayCell", 1, 3, "RamadanMakePilafDisplayCell")
end

function RamadanMakePilafStoreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanMakePilafStoreView_ui

