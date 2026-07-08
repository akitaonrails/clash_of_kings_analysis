----------------------------
-- Author: Elex
-- Date: 2019-04-02 Tuesday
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
local TacticalDepTotalPreView_ui = class("TacticalDepTotalPreView_ui")

--#ui propertys


--#function
function TacticalDepTotalPreView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepTotalPreView_ui.new()
	CustomUtility:LoadUi("TacticalDepTotalPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TacticalDepTotalPreView_ui:initLang()
	LabelSmoker:setText(self.m_Title, "9700207")
end

function TacticalDepTotalPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepTotalPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepTotalPreView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function TacticalDepTotalPreView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.TacticalDeploy.TacticalDepTotalPreCell", 1, 15, "TacticalDepTotalPreCell")
end

function TacticalDepTotalPreView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TacticalDepTotalPreView_ui

