----------------------------
-- Author: Elex
-- Date: 2026-03-06 Friday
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
local HonorRoadMainView_ui = class("HonorRoadMainView_ui")

--#ui propertys


--#function
function HonorRoadMainView_ui:create(owner, viewType, paramTable)
	local ret = HonorRoadMainView_ui.new()
	CustomUtility:LoadUi("HonorRoadMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HonorRoadMainView_ui:initLang()
end

function HonorRoadMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HonorRoadMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HonorRoadMainView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function HonorRoadMainView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function HonorRoadMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewTab", "game.activity.HonorRoad.HonorRoadTabCell", 0, 5, "HonorRoadTabCell")
end

function HonorRoadMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HonorRoadMainView_ui

