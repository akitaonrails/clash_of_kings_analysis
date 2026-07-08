----------------------------
-- Author: Elex
-- Date: 2018-06-05 Tuesday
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
local NewbeeCastleView_ui = class("NewbeeCastleView_ui")

--#ui propertys


--#function
function NewbeeCastleView_ui:create(owner, viewType, paramTable)
	local ret = NewbeeCastleView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewbeeCastleView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewbeeCastleView_ui:initLang()
end

function NewbeeCastleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewbeeCastleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewbeeCastleView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function NewbeeCastleView_ui:onGoldButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoldButtonClick", pSender, event)
end

function NewbeeCastleView_ui:initTableView()
	TableViewSmoker:createView(self, "m_boxListTableView", "game.activity.consumePoint.ConsumeActivityPointCell", 0, 6, "ConsumeActivityPointCell")
end

function NewbeeCastleView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewbeeCastleView_ui

