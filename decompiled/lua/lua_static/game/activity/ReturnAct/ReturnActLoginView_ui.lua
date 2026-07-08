----------------------------
-- Author: Elex
-- Date: 2022-06-16 Thursday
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
local ReturnActLoginView_ui = class("ReturnActLoginView_ui")

--#ui propertys


--#function
function ReturnActLoginView_ui:create(owner, viewType, paramTable)
	local ret = ReturnActLoginView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("ReturnActLoginView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReturnActLoginView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52247461")
end

function ReturnActLoginView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReturnActLoginView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReturnActLoginView_ui:initTableView()
	TableViewSmoker:createView(self, "m_LoginTB", "game.activity.ReturnAct.ReturnActLoginCell", 1, 10, "ReturnActLoginCell")
end

function ReturnActLoginView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReturnActLoginView_ui

