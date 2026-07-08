----------------------------
-- Author: Elex
-- Date: 2019-08-21 Wednesday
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
local HongBaoItemGetView_ui = class("HongBaoItemGetView_ui")

--#ui propertys


--#function
function HongBaoItemGetView_ui:create(owner, viewType, paramTable)
	local ret = HongBaoItemGetView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("HongBaoItemGetView1.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HongBaoItemGetView_ui:initLang()
	LabelSmoker:setText(self.m_tip1, "104994")
end

function HongBaoItemGetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HongBaoItemGetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HongBaoItemGetView_ui:onBackBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackBtnClick", pSender, event)
end

function HongBaoItemGetView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.FestivalActivities.HongBaoItemGetViewCell", 1, 10, "HongBaoItemGetViewCell")
end

function HongBaoItemGetView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HongBaoItemGetView_ui

