----------------------------
-- Author: Elex
-- Date: 2025-04-08 Tuesday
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
local OneRechargeView_ui = class("OneRechargeView_ui")

--#ui propertys


--#function
function OneRechargeView_ui:create(owner, viewType, paramTable)
	local ret = OneRechargeView_ui.new()
	CustomUtility:LoadUi("OneRechargeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function OneRechargeView_ui:initLang()
end

function OneRechargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneRechargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneRechargeView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function OneRechargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.OneRecharge.OneRechargeCell", 1, 4, "OneRechargeCell")
end

function OneRechargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return OneRechargeView_ui

