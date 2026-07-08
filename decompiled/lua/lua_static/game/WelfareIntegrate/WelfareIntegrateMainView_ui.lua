----------------------------
-- Author: Elex
-- Date: 2023-07-18 Tuesday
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
local WelfareIntegrateMainView_ui = class("WelfareIntegrateMainView_ui")

--#ui propertys


--#function
function WelfareIntegrateMainView_ui:create(owner, viewType, paramTable)
	local ret = WelfareIntegrateMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("WelfareIntegrateMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WelfareIntegrateMainView_ui:initLang()
end

function WelfareIntegrateMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareIntegrateMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WelfareIntegrateMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.WelfareIntegrate.WelfareIntegrateMainCell", 0, 8, "WelfareIntegrateMainCell")
end

function WelfareIntegrateMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WelfareIntegrateMainView_ui

