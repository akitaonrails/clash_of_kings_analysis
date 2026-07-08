----------------------------
-- Author: Elex
-- Date: 2020-02-13 Thursday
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
local AllianceDuelSoldierInfoView_ui = class("AllianceDuelSoldierInfoView_ui")

--#ui propertys


--#function
function AllianceDuelSoldierInfoView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelSoldierInfoView_ui.new()
	CustomUtility:LoadUi("AllianceDuelSoldierInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelSoldierInfoView_ui:initLang()
	ButtonSmoker:setText(self.m_btnExchange, "624061")
end

function AllianceDuelSoldierInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelSoldierInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelSoldierInfoView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function AllianceDuelSoldierInfoView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function AllianceDuelSoldierInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelSoldierInfoCell", 1, 5, "AllianceDuelSoldierInfoCell")
end

function AllianceDuelSoldierInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelSoldierInfoView_ui

