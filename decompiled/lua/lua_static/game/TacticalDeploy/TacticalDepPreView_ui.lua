----------------------------
-- Author: Elex
-- Date: 2019-02-21 Thursday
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
local TacticalDepPreView_ui = class("TacticalDepPreView_ui")

--#ui propertys


--#function
function TacticalDepPreView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepPreView_ui.new()
	CustomUtility:LoadUi("TacticalDepPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TacticalDepPreView_ui:initLang()
	LabelSmoker:setText(self.m_Title, "9700207")
end

function TacticalDepPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepPreView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function TacticalDepPreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.TacticalDeploy.TacticalDepBattlePropCell", 1, 15, "TacticalDepBattlePropCell")
end

function TacticalDepPreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TacticalDepPreView_ui

