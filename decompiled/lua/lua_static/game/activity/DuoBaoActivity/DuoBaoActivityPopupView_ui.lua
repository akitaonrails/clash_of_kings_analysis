----------------------------
-- Author: Elex
-- Date: 2018-05-23 Wednesday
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
local DuoBaoActivityPopupView_ui = class("DuoBaoActivityPopupView_ui")

--#ui propertys


--#function
function DuoBaoActivityPopupView_ui:create(owner, viewType, paramTable)
	local ret = DuoBaoActivityPopupView_ui.new()
	CustomUtility:LoadUi("DuoBaoActivityPopupView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DuoBaoActivityPopupView_ui:initLang()
end

function DuoBaoActivityPopupView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DuoBaoActivityPopupView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DuoBaoActivityPopupView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DuoBaoActivityPopupView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.DuoBaoActivity.DuoBaoActivityPopupCell", 1, 5, "DuoBaoActivityPopupCell")
end

function DuoBaoActivityPopupView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DuoBaoActivityPopupView_ui

