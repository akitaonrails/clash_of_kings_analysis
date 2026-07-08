----------------------------
-- Author: Elex
-- Date: 2018-03-27 Tuesday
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
local ResExchangeResView_ui = class("ResExchangeResView_ui")

--#ui propertys


--#function
function ResExchangeResView_ui:create(owner, viewType)
	local ret = ResExchangeResView_ui.new()
	CustomUtility:LoadUi("ResExchangeResView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ResExchangeResView_ui:initLang()
end

function ResExchangeResView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ResExchangeResView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ResExchangeResView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function ResExchangeResView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.ResExchangeRes.ResExchangeResCell", 1, 10, "ResExchangeResCell")
	TableViewSmoker:createView(self, "m_boxListTableView", "game.activity.ResExchangeRes.ResExchangeResBoxCell", 0, 7, "ResExchangeResBoxCell")
end

function ResExchangeResView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ResExchangeResView_ui

