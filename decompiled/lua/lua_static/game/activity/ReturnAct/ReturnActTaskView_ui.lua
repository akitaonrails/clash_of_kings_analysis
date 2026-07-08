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
local ReturnActTaskView_ui = class("ReturnActTaskView_ui")

--#ui propertys


--#function
function ReturnActTaskView_ui:create(owner, viewType, paramTable)
	local ret = ReturnActTaskView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("ReturnActTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReturnActTaskView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52247465")
	LabelSmoker:setText(self.m_lb2, "52247470")
	LabelSmoker:setText(self.m_lb3, "52247471")
	LabelSmoker:setText(self.m_lb4, "52247472")
end

function ReturnActTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReturnActTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReturnActTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTask", "game.activity.ReturnAct.ReturnActTaskCell", 1, 10, "ReturnActTaskCell")
	TableViewSmoker:createView(self, "m_tbPreView", "game.activity.ReturnAct.ReturnActRewardCell", 0, 3, "ReturnActRewardCell")
end

function ReturnActTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReturnActTaskView_ui

