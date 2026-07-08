----------------------------
-- Author: Elex
-- Date: 2018-03-16 Friday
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
local NewWarBuildInfo_ui = class("NewWarBuildInfo_ui")

--#ui propertys


--#function
function NewWarBuildInfo_ui:create(owner, viewType)
	local ret = NewWarBuildInfo_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewWarBuildInfo.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewWarBuildInfo_ui:initLang()
	LabelSmoker:setText(self.m_titleText, "110070")
	LabelSmoker:setText(self.m_timeDesLabel, "110198")
	ButtonSmoker:setText(self.m_warTimeBtn, "110199")
end

function NewWarBuildInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewWarBuildInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewWarBuildInfo_ui:onInfoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoClick", pSender, event)
end

function NewWarBuildInfo_ui:onWarTimeBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWarTimeBtnClick", pSender, event)
end

function NewWarBuildInfo_ui:initTableView()
	TableViewSmoker:createView(self, "m_timeTableView", "game.NewKingdomWar.NewWarBuildInfoTimeCell", 1, 9, "NewWarBuildInfoTimeCell")
end

function NewWarBuildInfo_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewWarBuildInfo_ui

