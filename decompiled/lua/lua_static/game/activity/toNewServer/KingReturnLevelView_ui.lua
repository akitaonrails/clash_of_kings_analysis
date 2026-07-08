----------------------------
-- Author: Elex
-- Date: 2018-11-13 Tuesday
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
local KingReturnLevelView_ui = class("KingReturnLevelView_ui")

--#ui propertys


--#function
function KingReturnLevelView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLevelView_ui.new()
	CustomUtility:LoadUi("KingReturnLevelView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnLevelView_ui:initLang()
end

function KingReturnLevelView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLevelView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnLevelView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnLevelCell", 1, 6, "KingReturnLevelCell")
end

function KingReturnLevelView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnLevelView_ui

