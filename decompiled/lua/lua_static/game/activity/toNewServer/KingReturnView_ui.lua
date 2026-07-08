----------------------------
-- Author: Elex
-- Date: 2019-02-14 Thursday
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
local KingReturnView_ui = class("KingReturnView_ui")

--#ui propertys


--#function
function KingReturnView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnView_ui.new()
	CustomUtility:LoadUi("KingReturnView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnView_ui:initLang()
end

function KingReturnView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnView_ui:onClickBackBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBackBtn", pSender, event)
end

function KingReturnView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.activity.toNewServer.KingReturnCell", 0, 6, "KingReturnCell")
end

function KingReturnView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnView_ui

