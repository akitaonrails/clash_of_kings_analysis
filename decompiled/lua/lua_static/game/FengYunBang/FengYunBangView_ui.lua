----------------------------
-- Author: Elex
-- Date: 2021-08-31 Tuesday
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
local FengYunBangView_ui = class("FengYunBangView_ui")

--#ui propertys


--#function
function FengYunBangView_ui:create(owner, viewType, paramTable)
	local ret = FengYunBangView_ui.new()
	CustomUtility:LoadUi("FengYunBangView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FengYunBangView_ui:initLang()
end

function FengYunBangView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FengYunBangView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FengYunBangView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FengYunBang.FengYunBangCell", 1, 5, "FengYunBangCell")
end

function FengYunBangView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FengYunBangView_ui

