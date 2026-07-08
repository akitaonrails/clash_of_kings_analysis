----------------------------
-- Author: Elex
-- Date: 2018-02-24 Saturday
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
local KingReturnConsumeView_ui = class("KingReturnConsumeView_ui")

--#ui propertys


--#function
function KingReturnConsumeView_ui:create(owner, viewType,s)
	local ret = KingReturnConsumeView_ui.new()
	CustomUtility:DoRes(509, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("KingReturnConsumeView.ccbi", ret, owner, false, viewType,s)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function KingReturnConsumeView_ui:initLang()
end

function KingReturnConsumeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnConsumeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnConsumeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnConsumeCell", 1, 6, "KingReturnConsumeCell")
end

function KingReturnConsumeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnConsumeView_ui

