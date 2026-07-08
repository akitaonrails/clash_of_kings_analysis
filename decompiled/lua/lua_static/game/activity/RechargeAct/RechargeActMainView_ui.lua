----------------------------
-- Author: Elex
-- Date: 2025-04-02 Wednesday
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
local RechargeActMainView_ui = class("RechargeActMainView_ui")

--#ui propertys


--#function
function RechargeActMainView_ui:create(owner, viewType, paramTable)
	local ret = RechargeActMainView_ui.new()
	CustomUtility:DoRes(506, true)
	CustomUtility:LoadUi("RechargeActMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeActMainView_ui:initLang()
end

function RechargeActMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeActMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeActMainView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function RechargeActMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView24", "game.activity.RechargeAct.RechargeActCell", 1, 10, "RechargeActCell")
end

function RechargeActMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeActMainView_ui

