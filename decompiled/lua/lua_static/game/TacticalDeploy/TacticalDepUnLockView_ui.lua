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
local TacticalDepUnLockView_ui = class("TacticalDepUnLockView_ui")

--#ui propertys


--#function
function TacticalDepUnLockView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepUnLockView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TacticalDepUnLockView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TacticalDepUnLockView_ui:initLang()
end

function TacticalDepUnLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepUnLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepUnLockView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function TacticalDepUnLockView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.TacticalDeploy.TacticalDepBattlePropCell", 1, 9, "TacticalDepBattlePropCell")
end

function TacticalDepUnLockView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TacticalDepUnLockView_ui

