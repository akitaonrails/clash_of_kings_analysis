----------------------------
-- Author: Elex
-- Date: 2022-12-02 Friday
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
local JourneyOfKingView_ui = class("JourneyOfKingView_ui")

--#ui propertys


--#function
function JourneyOfKingView_ui:create(owner, viewType, paramTable)
	local ret = JourneyOfKingView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("JourneyOfKingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function JourneyOfKingView_ui:initLang()
	LabelSmoker:setText(self.m_lbClick, "684121")
end

function JourneyOfKingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function JourneyOfKingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function JourneyOfKingView_ui:onBtnCardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCardClick", pSender, event)
end

function JourneyOfKingView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function JourneyOfKingView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function JourneyOfKingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbIcons", "game.ThemeGuide.JourneyOfKingCell", 0, 4, "JourneyOfKingCell")
end

function JourneyOfKingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return JourneyOfKingView_ui

