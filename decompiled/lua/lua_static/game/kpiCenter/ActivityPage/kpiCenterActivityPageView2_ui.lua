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
local kpiCenterActivityPageView2_ui = class("kpiCenterActivityPageView2_ui")

--#ui propertys


--#function
function kpiCenterActivityPageView2_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterActivityPageView2_ui.new()
	CustomUtility:LoadUi("kpiCenterActivityPageView2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function kpiCenterActivityPageView2_ui:initLang()
end

function kpiCenterActivityPageView2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterActivityPageView2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterActivityPageView2_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView", "game.kpiCenter.ActivityPage.kpiCenterActivityPageCell", 1, 5, "kpiCenterActivityPageCell")
end

function kpiCenterActivityPageView2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return kpiCenterActivityPageView2_ui

