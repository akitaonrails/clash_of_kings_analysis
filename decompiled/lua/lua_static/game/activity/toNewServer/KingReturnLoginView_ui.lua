----------------------------
-- Author: Elex
-- Date: 2019-03-22 Friday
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
local KingReturnLoginView_ui = class("KingReturnLoginView_ui")

--#ui propertys


--#function
function KingReturnLoginView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnLoginView_ui.new()
	CustomUtility:LoadUi("KingReturnLoginView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnLoginView_ui:initLang()
end

function KingReturnLoginView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnLoginView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnLoginView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnLoginCell", 1, 6, "KingReturnLoginCell")
end

function KingReturnLoginView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnLoginView_ui

