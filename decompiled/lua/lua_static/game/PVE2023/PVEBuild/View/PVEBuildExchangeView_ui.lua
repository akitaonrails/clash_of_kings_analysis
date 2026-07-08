----------------------------
-- Author: Elex
-- Date: 2024-04-02 Tuesday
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
local PVEBuildExchangeView_ui = class("PVEBuildExchangeView_ui")

--#ui propertys


--#function
function PVEBuildExchangeView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildExchangeView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVEBuildExchangeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVEBuildExchangeView_ui:initLang()
end

function PVEBuildExchangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildExchangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function PVEBuildExchangeView_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function PVEBuildExchangeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headList6", "game.PVE2023.PVETeamCell", 0, 10, "PVETeamCell")
	TableViewSmoker:createView(self, "m_headList7", "game.PVE2023.PVETeamCell", 0, 10, "PVETeamCell")
	TableViewSmoker:createView(self, "m_headList9", "game.PVE2023.PVETeamCell", 0, 10, "PVETeamCell")
end

function PVEBuildExchangeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVEBuildExchangeView_ui

