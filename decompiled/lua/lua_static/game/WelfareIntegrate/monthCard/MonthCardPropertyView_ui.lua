----------------------------
-- Author: Elex
-- Date: 2019-03-07 Thursday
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
local MonthCardPropertyView_ui = class("MonthCardPropertyView_ui")

--#ui propertys


--#function
function MonthCardPropertyView_ui:create(owner, viewType, paramTable)
	local ret = MonthCardPropertyView_ui.new()
	CustomUtility:LoadUi("MonthCardPropertyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MonthCardPropertyView_ui:initLang()
end

function MonthCardPropertyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthCardPropertyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthCardPropertyView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MonthCardPropertyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.monthCard.MonthCardPropertyCell", 1, 20, "MonthCardPropertyCell")
end

function MonthCardPropertyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MonthCardPropertyView_ui

