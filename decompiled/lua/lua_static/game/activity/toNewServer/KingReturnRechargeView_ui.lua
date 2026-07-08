----------------------------
-- Author: Elex
-- Date: 2018-02-24 Saturday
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
local KingReturnRechargeView_ui = class("KingReturnRechargeView_ui")

--#ui propertys


--#function
function KingReturnRechargeView_ui:create(owner, viewType,s)
	local ret = KingReturnRechargeView_ui.new()
	CustomUtility:DoRes(509, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("KingReturnRechargeView.ccbi", ret, owner, false, viewType,s)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function KingReturnRechargeView_ui:initLang()
end

function KingReturnRechargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnRechargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnRechargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnRechargeCell", 1, 6, "KingReturnRechargeCell")
end

function KingReturnRechargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnRechargeView_ui

