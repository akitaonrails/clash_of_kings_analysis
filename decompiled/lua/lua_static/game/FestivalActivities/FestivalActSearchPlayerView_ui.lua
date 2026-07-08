----------------------------
-- Author: Elex
-- Date: 2020-03-17 Tuesday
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
local FestivalActSearchPlayerView_ui = class("FestivalActSearchPlayerView_ui")

--#ui propertys


--#function
function FestivalActSearchPlayerView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActSearchPlayerView_ui.new()
	CustomUtility:LoadUi("FestivalActSearchPlayerView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActSearchPlayerView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "150537")
	ButtonSmoker:setText(self.m_searchBtn, "115269")
end

function FestivalActSearchPlayerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActSearchPlayerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActSearchPlayerView_ui:onBackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBackClick", pSender, event)
end

function FestivalActSearchPlayerView_ui:onSearchClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClick", pSender, event)
end

function FestivalActSearchPlayerView_ui:onInviteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInviteClick", pSender, event)
end

function FestivalActSearchPlayerView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function FestivalActSearchPlayerView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.FestivalActivities.FestivalActSearchPlayerCell", 1, 8, "FestivalActSearchPlayerCell")
end

function FestivalActSearchPlayerView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActSearchPlayerView_ui

