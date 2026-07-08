----------------------------
-- Author: Elex
-- Date: 2019-02-20 Wednesday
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
local TacticalDepUnLockAorView_ui = class("TacticalDepUnLockAorView_ui")

--#ui propertys


--#function
function TacticalDepUnLockAorView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepUnLockAorView_ui.new()
	CustomUtility:LoadUi("TacticalDepUnLockAorView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TacticalDepUnLockAorView_ui:initLang()
	LabelSmoker:setText(self.m_labelLimit, "153595")
	LabelSmoker:setText(self.m_learnLabel, "9700208")
end

function TacticalDepUnLockAorView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepUnLockAorView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepUnLockAorView_ui:onClickLearn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLearn", pSender, event)
end

function TacticalDepUnLockAorView_ui:initTableView()
	TableViewSmoker:createView(self, "m_limitTbl", "game.TacticalDeploy.TacticalDepLvUpCell", 1, 7, "TacticalDepLvUpCell")
end

function TacticalDepUnLockAorView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TacticalDepUnLockAorView_ui

