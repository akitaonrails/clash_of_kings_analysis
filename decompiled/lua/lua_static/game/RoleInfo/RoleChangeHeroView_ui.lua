----------------------------
-- Author: Elex
-- Date: 2019-12-18 Wednesday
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
local RoleChangeHeroView_ui = class("RoleChangeHeroView_ui")

--#ui propertys


--#function
function RoleChangeHeroView_ui:create(owner, viewType, paramTable)
	local ret = RoleChangeHeroView_ui.new()
	CustomUtility:LoadUi("RoleChangeHeroView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RoleChangeHeroView_ui:initLang()
end

function RoleChangeHeroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleChangeHeroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoleChangeHeroView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function RoleChangeHeroView_ui:onOKButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOKButtonClick", pSender, event)
end

function RoleChangeHeroView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.RoleInfo.RolePropertyChangeCell", 1, 4, "RolePropertyChangeCell")
end

function RoleChangeHeroView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoleChangeHeroView_ui

