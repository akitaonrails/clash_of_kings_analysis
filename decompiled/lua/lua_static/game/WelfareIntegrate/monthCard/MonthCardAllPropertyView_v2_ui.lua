----------------------------
-- Author: Elex
-- Date: 2020-03-27 Friday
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
local MonthCardAllPropertyView_v2_ui = class("MonthCardAllPropertyView_v2_ui")

--#ui propertys


--#function
function MonthCardAllPropertyView_v2_ui:create(owner, viewType, paramTable)
	local ret = MonthCardAllPropertyView_v2_ui.new()
	CustomUtility:LoadUi("MonthCardAllPropertyView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MonthCardAllPropertyView_v2_ui:initLang()
end

function MonthCardAllPropertyView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonthCardAllPropertyView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonthCardAllPropertyView_v2_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function MonthCardAllPropertyView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.monthCard.MonthCardPropertyCell", 1, 8, "MonthCardPropertyCell")
end

function MonthCardAllPropertyView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MonthCardAllPropertyView_v2_ui

