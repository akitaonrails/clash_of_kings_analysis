----------------------------
-- Author: Elex
-- Date: 2018-03-02 Friday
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
local FeedBackView_ui = class("FeedBackView_ui")

--#ui propertys


--#function
function FeedBackView_ui:create(owner, viewType)
	local ret = FeedBackView_ui.new()
	CustomUtility:LoadUi("FeedBackView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FeedBackView_ui:initLang()
end

function FeedBackView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FeedBackView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FeedBackView_ui:onGoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoButtonClick", pSender, event)
end

function FeedBackView_ui:onTipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipClick", pSender, event)
end

function FeedBackView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView11", "game.FeedBack.FeedBackCell", 1, 4, "FeedBackCell")
end

function FeedBackView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FeedBackView_ui

