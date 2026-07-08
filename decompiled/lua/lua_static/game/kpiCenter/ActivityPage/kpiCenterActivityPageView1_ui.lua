----------------------------
-- Author: Elex
-- Date: 2025-06-04 Wednesday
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
local kpiCenterActivityPageView1_ui = class("kpiCenterActivityPageView1_ui")

--#ui propertys


--#function
function kpiCenterActivityPageView1_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterActivityPageView1_ui.new()
	CustomUtility:LoadUi("kpiCenterActivityPageView1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function kpiCenterActivityPageView1_ui:initLang()
end

function kpiCenterActivityPageView1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterActivityPageView1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterActivityPageView1_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView", "game.kpiCenter.ActivityPage.kpiCenterActivityPageCell", 1, 5, "kpiCenterActivityPageCell")
end

function kpiCenterActivityPageView1_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return kpiCenterActivityPageView1_ui

