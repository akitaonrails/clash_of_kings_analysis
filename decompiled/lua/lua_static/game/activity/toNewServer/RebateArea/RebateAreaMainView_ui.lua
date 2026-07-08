----------------------------
-- Author: Elex
-- Date: 2019-11-05 Tuesday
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
local RebateAreaMainView_ui = class("RebateAreaMainView_ui")

--#ui propertys


--#function
function RebateAreaMainView_ui:create(owner, viewType, paramTable)
	local ret = RebateAreaMainView_ui.new()
	CustomUtility:LoadUi("RebateAreaMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RebateAreaMainView_ui:initLang()
end

function RebateAreaMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RebateAreaMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RebateAreaMainView_ui:onClickBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBackBtn", pSender, event)
end

function RebateAreaMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.activity.toNewServer.RebateArea.RebateAreaMainCell", 0, 6, "RebateAreaMainCell")
end

function RebateAreaMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RebateAreaMainView_ui

