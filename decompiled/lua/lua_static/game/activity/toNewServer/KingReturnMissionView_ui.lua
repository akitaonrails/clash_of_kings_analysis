----------------------------
-- Author: Elex
-- Date: 2018-11-26 Monday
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
local KingReturnMissionView_ui = class("KingReturnMissionView_ui")

--#ui propertys


--#function
function KingReturnMissionView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnMissionView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("KingReturnMissionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnMissionView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton31, "102137")
end

function KingReturnMissionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnMissionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnMissionView_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function KingReturnMissionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnMissionCell", 1, 6, "KingReturnMissionCell")
end

function KingReturnMissionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnMissionView_ui

