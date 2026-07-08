----------------------------
-- Author: Elex
-- Date: 2020-09-24 Thursday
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
local AllPeopleActView_ui = class("AllPeopleActView_ui")

--#ui propertys


--#function
function AllPeopleActView_ui:create(owner, viewType, paramTable)
	local ret = AllPeopleActView_ui.new()
	CustomUtility:LoadUi("AllPeopleActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllPeopleActView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "671362")
end

function AllPeopleActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllPeopleActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllPeopleActView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AllPeopleActView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.AllPeopleActivity.AllPeopleActCell", 1, 3, "AllPeopleActCell")
end

function AllPeopleActView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllPeopleActView_ui

