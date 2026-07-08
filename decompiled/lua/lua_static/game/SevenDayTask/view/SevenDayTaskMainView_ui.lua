----------------------------
-- Author: Elex
-- Date: 2022-08-03 Wednesday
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
local SevenDayTaskMainView_ui = class("SevenDayTaskMainView_ui")

--#ui propertys


--#function
function SevenDayTaskMainView_ui:create(owner, viewType, paramTable)
	local ret = SevenDayTaskMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SevenDayTaskMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SevenDayTaskMainView_ui:initLang()
end

function SevenDayTaskMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayTaskMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDayTaskMainView_ui:onCloseBtnTouch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnTouch", pSender, event)
end

function SevenDayTaskMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_taskList", "game.SevenDayTask.view.SevenDayTaskCell", 1, 10, "SevenDayTaskCell")
	TableViewSmoker:createView(self, "m_dayList", "game.SevenDayTask.view.SevenDayTaskDateTab", 0, 7, "SevenDayTaskDateTab")
end

function SevenDayTaskMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SevenDayTaskMainView_ui

