----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local SevenYearCountDownActPage_ui = class("SevenYearCountDownActPage_ui")

--#ui propertys


--#function
function SevenYearCountDownActPage_ui:create(owner, viewType, paramTable)
	local ret = SevenYearCountDownActPage_ui.new()
	CustomUtility:LoadUi("SevenYearCountDownActPage.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SevenYearCountDownActPage_ui:initLang()
end

function SevenYearCountDownActPage_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenYearCountDownActPage_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenYearCountDownActPage_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.SevenYearCountDown.SevenYearCountDownActCell", 1, 4, "SevenYearCountDownActCell")
end

function SevenYearCountDownActPage_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SevenYearCountDownActPage_ui

